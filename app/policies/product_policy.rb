class ProductPolicy < RecordablePolicy
  def can_index?
    bucket_admin?
  end

  def can_show?(recording)
    assert_recordable!(recording)

    bucket_admin?
  end

  def can_create?
    bucket_admin?
  end

  def can_edit?(recording)
    assert_recordable!(recording)

    bucket_admin?
  end

  def can_delete?(recording)
    assert_recordable!(recording)

    bucket_admin?
  end
end
