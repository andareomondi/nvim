-- Inline images (kitty graphics protocol) via image.nvim.
-- Needs kitty >= 28 and ImageMagick (`magick` on PATH). Without them the plugin stays inactive.
return {
  {
    "3rd/image.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      backend = "kitty",
      processor = "magick_cli",
      max_width_window_percentage = 60,
      max_height_window_percentage = 50,
      hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.svg" },
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = false,
          download_remote_images = false,
          only_render_image_at_cursor = true,
          filetypes = { "markdown" },
        },
      },
    },
  },
}
