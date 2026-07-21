class Operations::SidebarActions < ActionsBase
  def dashboard_link
    view.link_to "Dashboard",
                 view.operations_root_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if dashboard_active?)
                 ]
  end

  def buckets_link
    view.link_to "Buckets",
                 view.operations_buckets_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "operations/buckets")
                 ]
  end

  def users_link
    view.link_to "Users",
                 view.operations_users_path,
                 class: [
                   "management-sidebar__link",
                   ("management-sidebar__link--active" if view.controller_path == "operations/users")
                 ]
  end

  private

  def dashboard_active?
    view.current_page?(view.operations_root_path) || view.current_page?(view.operations_dashboard_path)
  end
end
