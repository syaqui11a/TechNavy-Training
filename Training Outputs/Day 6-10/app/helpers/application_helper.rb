module ApplicationHelper
  def form_error_message(errors)
    return t("forms.required_fields") if errors.any? { |error| error.type == :blank }

    errors.first&.full_message
  end

  def form_input_options(invalid: false, compact: false)
    {
      class: class_names(
        "mt-1 block w-full rounded-lg border bg-white px-3 py-2 text-slate-900 focus:outline-2",
        "text-sm" => compact,
        "border-red-500 focus:border-red-600 focus:outline-red-600" => invalid,
        "border-slate-300 focus:border-midnight-600 focus:outline-midnight-600" => !invalid
      ),
      aria: ({ invalid: true } if invalid)
    }.compact
  end
end
