-- The launcher and the game share a class; only the launcher has no title.
-- The game's title is sometimes padded with zero-width characters, so match any title.
o.window({ class = "^pioneergame\\.exe$", title = "^$" }, { float = true })
o.window({ class = "^pioneergame\\.exe$", title = "." }, { fullscreen = true })
o.window("conhost\\.exe", { float = true })
