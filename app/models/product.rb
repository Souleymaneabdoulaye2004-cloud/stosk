class Product < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :current_stock, numericality: { greater_than_or_equal_to: 0 }

  def update_product_stock
    if entry?
      product.increment!(:stock, quantity)
    elsif exit?
      raise "Stock insuffisant" if product.stock < quantity
      product.decrement!(:stock, quantity)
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
