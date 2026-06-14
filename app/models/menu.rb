class Menu
  def self.data
    file_path = Rails.root.join("app", "data", "menu.json")
    JSON.parse(File.read(file_path))
  end
end
