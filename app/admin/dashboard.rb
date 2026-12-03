# frozen_string_literal: true

# The admin home page, shown right after the admin logs in.
ActiveAdmin.register_page "Dashboard" do
  # Puts "Dashboard" first in the top menu bar.
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard") }

  # The content of the page: a simple welcome message.
  content title: proc { I18n.t("active_admin.dashboard") } do
    div class: "blank_slate_container", id: "dashboard_default_message" do
      span class: "blank_slate" do
        span I18n.t("active_admin.dashboard_welcome.welcome")
        small I18n.t("active_admin.dashboard_welcome.call_to_action")
      end
    end
  end
end
