class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  attr_writer :login

  enum :role, user: 0, admin: 1

  def login
    @login || self.phone || self.email
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login).to_s.strip

    return nil if login.blank?

    if login.match?(URI::MailTo::EMAIL_REGEXP)
      where([ "lower(email) = :value", { value: login.downcase } ]).first
    else
      normalized_phone = login.gsub(/\D/, "")

      phone_query = where(phone: login)

      if normalized_phone.present?
        compact_phone_sql = "REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone, ' ', ''), '-', ''), '(', ''), ')', ''), '.', ''), '+', '')"
        phone_query = phone_query
          .or(where(phone: normalized_phone))
          .or(where("#{compact_phone_sql} = ?", normalized_phone))
      end

      phone_query.first
    end
  end

  def self.search(query)
    return all.order("created_at desc") if query.blank?
    build_where_query(all, query).order("created_at desc")
  end

  def self.build_where_query(all, query)
    queries = all
    queries = queries.where("created_at >= ?", query[:created_from]) unless query[:created_from].blank?
    queries = queries.where("created_at <= ?", DateTime.strptime(query[:created_to], "%m/%d/%Y").end_of_day) unless query[:created_to].blank?
    queries = queries.where(profile: query[:profile]) unless query[:profile].blank?
    search_term = "%#{query[:query]}%"
    queries = queries.where("LOWER(phone) LIKE :search_term OR LOWER(email) LIKE :search_term", search_term: search_term.downcase) unless query[:query].blank?
    queries
  end
end
