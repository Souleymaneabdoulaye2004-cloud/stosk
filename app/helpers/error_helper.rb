module ErrorHelper
  def form_field_error_helper(resource, field)
    resource.errors[field].present? ? raw("<div class='help text-xs text-red-600 z-30'>#{resource.errors[field]&.to_sentence}</div>") : ""
  end

  def form_field_error_label_helper(resource, field)
    resource.errors[field].present? ? "text-xs text-red-600" : ""
  end

  def form_field_error_border_helper(resource, field)
    resource.errors[field].present? ? "border border-red-700 rounded" : ""
  end

  def form_input_error_helper(resource, field)
    resource.errors[field].present? ? "border border-red-700 input" : ""
  end
end