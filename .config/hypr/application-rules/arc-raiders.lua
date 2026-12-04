-- The launcher and the game share a class; only the launcher has no title.
-- The game's title is sometimes padded with zero-width characters, so match any title.
o.window({ class = "^pioneergame\\.exe$", title = "^$" }, { float = true })
-- In windowed mode the game leaves fullscreen right after it opens, so ignore its own
-- fullscreen requests; SUPER+F still toggles it. Keeps Omarchy's maximize suppression.
o.window({ class = "^pioneergame\\.exe$", title = ".+" }, {
  fullscreen = true,
  suppress_event = "maximize fullscreen",
})
o.window("conhost\\.exe", { float = true })
