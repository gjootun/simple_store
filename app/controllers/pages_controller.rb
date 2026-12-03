class PagesController < ApplicationController
  # Public "show" page for About / Contact (feature 1.4).
  # Written by hand, not scaffolded.
  def show
    @page = Page.find_by!(slug: params[:slug])
  end
end
