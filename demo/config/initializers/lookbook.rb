Rails.application.configure do
  config.view_component.previews.default_layout = "preview"

  # ViewComponent only adds this path in development and test, but previews
  # rendering templates need it in production as well
  config.view_component.previews.paths |= [Rails.root.join("test/components/previews").to_s]

  config.lookbook.preview_display_options = {
    theme: %w[light dark]
  }

  # The theme of previews embedded in the docs follows the site theme
  config.lookbook.preview_embeds.display_option_controls = false
end
