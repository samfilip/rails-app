class Menu
  def self.all_items
    file_path = Rails.root.join("app", "data", "menu.json")
    JSON.parse(File.read(file_path))
  end

  def self.find(item_id)
    all_items.find { |item| item["item_id"] == item_id.to_i }
  end

  def all_items
    self.class.all_items
  end

  def find(item_id)
    self.class.find(item_id)
  end
end
