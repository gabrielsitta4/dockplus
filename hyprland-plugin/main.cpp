#include <format>
#include <vector>

#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/event/EventBus.hpp>
#include <hyprland/src/desktop/state/WindowState.hpp>

#if __has_include(<hyprland/src/ipc/s2/S2.hpp>)
#define HYPRLAND_WINDOW_BACKENDS
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/ipc/s2/S2.hpp>
#define private public
#include <hyprland/src/desktop/view/window/WaylandBackend.hpp>
#include <hyprland/src/protocols/XDGShell.hpp>
#undef private
#else
#include <hyprland/src/desktop/view/Window.hpp>
#include <hyprland/src/managers/EventManager.hpp>
#define private public
#include <hyprland/src/protocols/XDGShell.hpp>
#undef private
#endif

namespace {
    struct SWatch {
        WP<CXDGToplevelResource> toplevel;
        CHyprSignalListener      stateChanged;
    };

    CHyprSignalListener windowCreated;
    std::vector<SWatch> watches;

    SP<CXDGSurfaceResource> xdgSurface(PHLWINDOW window) {
#ifdef HYPRLAND_WINDOW_BACKENDS
        auto backend = dynamic_cast<Desktop::View::CWaylandBackend*>(&window->backend());
        return backend ? backend->m_resource.lock() : nullptr;
#else
        return window->m_xdgSurface.lock();
#endif
    }

    void postMinimized(PHLWINDOW window) {
        auto data = std::format("{:x},1", reinterpret_cast<uintptr_t>(window.get()));
#ifdef HYPRLAND_WINDOW_BACKENDS
        IPC::Socket2::sock()->postEvent({"minimized", data});
#else
        g_pEventManager->postEvent(SHyprIPCEvent{"minimized", data});
#endif
    }

    void advertiseMinimize(CXDGToplevelResource* toplevel) {
        if (toplevel->m_resource->version() < 5)
            return;
        wl_array caps;
        wl_array_init(&caps);
        for (auto cap : {XDG_TOPLEVEL_WM_CAPABILITIES_FULLSCREEN, XDG_TOPLEVEL_WM_CAPABILITIES_MAXIMIZE, XDG_TOPLEVEL_WM_CAPABILITIES_MINIMIZE})
            *static_cast<uint32_t*>(wl_array_add(&caps, sizeof(uint32_t))) = cap;
        toplevel->m_resource->sendWmCapabilities(&caps);
        wl_array_release(&caps);
    }

    void watch(PHLWINDOW window, bool alreadyMapped) {
        std::erase_if(watches, [](const SWatch& w) { return w.toplevel.expired(); });
        if (!window)
            return;
        auto surface = xdgSurface(window);
        if (!surface || !surface->m_toplevel)
            return;
        auto toplevel = surface->m_toplevel.lock();
        auto raw      = toplevel.get();
        advertiseMinimize(raw);
        if (alreadyMapped)
            surface->scheduleConfigure();
        PHLWINDOWREF ref = window;
        watches.push_back({toplevel, toplevel->m_events.stateChanged.listen([raw, ref] {
                               if (!raw->m_state.requestsMinimize.value_or(false))
                                   return;
                               if (auto w = ref.lock())
                                   postMinimized(w);
                           })});
    }
}

APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    windowCreated = Event::bus()->m_events.window.create.listen([](PHLWINDOW window) { watch(window, false); });
    for (const auto& window : Desktop::windowState()->windows())
        watch(window, true);
    return {"dockplus-minimize", "Sends the minimize button of Wayland apps to DockPlus", "gabrielsitta4", "1.0.0"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    windowCreated.reset();
    watches.clear();
}
