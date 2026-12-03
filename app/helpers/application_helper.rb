module ApplicationHelper
  def money(amount)
    number_to_currency(amount)
  end

  def nav_categories
    @nav_categories ||= Category.order(:name)
  end

  # Feature 4.1.3: breadcrumbs up to three levels deep.
  # Usage in a view:  <% breadcrumb ["Home", root_path], ["Jerky", category_path(c)], ["Page title"] %>
  # The last crumb is the current page and is not a link.
  def breadcrumb(*crumbs)
    content_for :breadcrumbs, render("shared/breadcrumbs", crumbs: crumbs)
  end

  # Bootstrap alert colour for each flash key. cart_message is our own key (4.2.3).
  def flash_class(key)
    { "notice" => "success", "alert" => "danger", "cart_message" => "info" }.fetch(key.to_s, "secondary")
  end
end
