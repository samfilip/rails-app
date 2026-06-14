class MenusController < ApplicationController
  def create
    items = params[:items]

    if items.nil? || !items.is_a?(Array)
      render json: { error: "Invalid items parameter" }, status: :unprocessable_entity
      return
    end

    line_items = items.map.with_index do |item, idx|
      qty = item[:qty]
      menu_item = Menu.find(item[:item_id])

      unless menu_item.present?
        return render_error("Please pass a valid menu item id")
      end

      unless qty.present? && qty.is_a.integer?
        return render_error("#{item} quantity not specified")
      end

      return { menu_item:, qty: }
    end

    render json: line_items
  end

  private

  def render_error(message)
    render json: { error: message }, status: :bad_request
  end
end
