module ApplicationHelper
  # Inline SVG icon from app/views/icons/_<name>.html.erb. Renders nothing for a nil name.
  def icon(name, css_class: "size-full")
    return if name.blank?
    render "icons/#{name}", css_class: css_class, title: "Icon: #{name.to_s.humanize}"
  end

  # URL for an image that is either an Active Storage attachment (served as
  # its :display variant when it can be resized) or a plain URL string.
  def image_source(image)
    case image
    when String then image
    when ActiveStorage::Attached::One
      image.variable? ? url_for(image.variant(:display)) : url_for(image)
    end
  end

  # Breadcrumb trail. Each crumb is a hash with optional :icon, :link and :text.
  def breadcrumbs(*crumbs)
    render "shared/breadcrumbs", crumbs: crumbs
  end

  # CSS-only dropdown menu.
  #   text   - label for the toggle
  #   icon   - icon name for the toggle (or nil)
  #   button - style the toggle as a raised button
  #   links  - hashes with :text, :path and optional :icon, :method, :confirm,
  #            :hidden, :disabled and :styles
  def menu_toggle(text, icon_name, button, *links)
    links = links.reject { |l| l[:hidden] }
    return if links.empty?
    render "shared/menu_toggle",
      menu_id: "toggle-menu-#{SecureRandom.hex(8)}",
      text: text, icon_name: icon_name, button: button, links: links
  end
end
