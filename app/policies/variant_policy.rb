class VariantPolicy < RecordablePolicy
  def can_create?(product_recording)
    assert_product!(product_recording)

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

  private

  def assert_product!(recording)
    return if recording.recordable_type == "Product"

    raise ArgumentError, "#{self.class.name} cannot authorize a variant for #{recording.recordable_type}"
  end
end
