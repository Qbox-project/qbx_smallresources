# Example Config

```lua
return {
    enabled = true, -- enables this module
    menu = {
        copyToClipboard = true, -- after teleporting to an emitter with /staticemitters (ace `admin`) copy its position to the clipboard
    },
    gameBuild = {
        [3751] = { -- only used on this game build or a newer one
            ['example'] = {
                disable = false, -- true turns off every emitter in this group for all players
                emitters = {
                    ['example_emitter_loc_1'] = {
                        disable = false, -- true turns off this emitter for all players
                        position = vec3(-2584.98, 1885.89, 163.01) -- pos to teleport for this specific emitter
                    },
                }
            }
        }
    }
}
```

Restart `qbx_smallresources` after changing the config.
