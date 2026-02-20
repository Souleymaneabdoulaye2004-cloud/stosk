module NoticeHelper
  ALERT_CSS = {
    "alert" => "bg-red-100 text-red-700",
    "error" => "bg-red-100 text-red-700",
    "success" => "bg-green-100 text-green-700",
    "notice" => "bg-green-100 text-green-700",
    "info" => "bg-blue-100 text-blue-700",
    "warning" => "bg-yellow-100 text-yellow-700"
  }.freeze

  def alert_style(value)
    ALERT_CSS[value]
  end

  def alert_icon(status)
    case status
    when "alert"
      <<-ICON
        <i class="fa-solid fa-circle-xmark text-red-500 inline mr-3"></i>
      ICON
    when "error"
      <<-ICON
        <i class="fa-solid fa-circle-xmark text-red-500 inline mr-3"></i>
      ICON
    when "success"
      <<-ICON
        <i class="fa-solid fa-circle-check text-green-500 inline mr-3"></i>
      ICON
    when "notice"
      <<-ICON
        <i class="fa-solid fa-circle-check text-green-500 inline mr-3"></i>
      ICON
    when "info"
      <<-ICON
        <i class="fa-solid fa-circle-info text-blue-500 inline mr-3"></i>
      ICON
    when "warning"
      <<-ICON
        <i class="fa-solid fa-triangle-exclamation text-yellow-500 inline mr-3"></i>
      ICON
    else
      <<-ICON
        <i class="fa-solid fa-circle-info inline mr-3"></i>
      ICON
    end
  end
end
