class Admin::SidebarActions < ActionsBase
  def dashboard_link
    view.link_to "Dashboard",
                 view.admin_root_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if dashboard_active?)
                 ]
  end

  def members_link
    view.link_to "Members",
                 view.admin_members_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "admin/members")
                 ]
  end

  def articles_link
    view.link_to "Articles",
                 view.admin_articles_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "admin/articles")
                 ]
  end

  def products_link
    view.link_to "Products",
                 view.admin_products_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "admin/products")
                 ]
  end

  def invitations_link
    view.link_to "Invitations",
                 view.admin_invitations_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "admin/invitations")
                 ]
  end

  private

  def dashboard_active?
    view.current_page?(view.admin_root_path) || view.current_page?(view.admin_dashboard_path)
  end
end
