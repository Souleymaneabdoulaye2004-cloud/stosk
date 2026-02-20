class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  def self.human_enum_name(enum_name, enum_value)
    enum_i18n_key = enum_name.to_s.pluralize
    I18n.t("enum.#{model_name.i18n_key}.#{enum_i18n_key}.#{enum_value}")
  end

  def self.human_enum_collection(enum_name)
    send(enum_name.to_s.pluralize).keys.collect { |val| [ human_enum_name(enum_name, val), val ] }
  end
end
