# TibiaBot development decisions

- Keep Main, Cave, Target and HP usable in the narrow client sidebar. Show the selected class in compact view and keep a working Show all controls fallback.
- Group class controls together. Provide clear status, plain-language help, and explicit green ON and red OFF states where supported. Prefer a single active spell controller with predictable healing priority.
- Keep movement optional and preserve existing settings, routes and independent client slots. Keep Monk out of the standard bundle.
- Use version_class_slot for individual ZIPs and profile folders. Build with scripts/clients.py and derive the version from main.lua. Do not publish private routes or personal storage.
- Maintain the roadmap. Continue inventory and supply work before dedicated Druid and Sorcerer modules. Run Lua simulations and distinguish test results from live client behavior.
