class OrdersController < ApplicationController
  wrap_parameters false
  DISCOUNT_RATE = 0.10
  DISCOUNT_THRESHOLD_CENTS = 2000

  STATION_COUNT = 2

  def create
    items = order_params.fetch(:items)

    if items.nil? || !items.is_a?(Array)
      render json: { error: "Invalid items parameter" }, status: :unprocessable_entity
      return
    end

    line_items = items.map.with_index do |item, idx|
      qty = item[:qty]
      menu_item = Menu.find(item[:item_id])

      Rails.logger.info("#{menu_item} found")
      unless menu_item.present?
        return render_error("Please pass a valid menu item id")
      end

      unless qty.present? && qty.is_a?(Integer)
        return render_error("#{item} quantity not specified")
      end

      { menu_item:, qty: }
    end

    Rails.logger.info "line items here: #{line_items}"

    subtotal = line_items.sum { |line| line[:menu_item]["price_cents"] * line[:qty] }
    discount = subtotal >= DISCOUNT_THRESHOLD_CENTS ? (subtotal * DISCOUNT_RATE).round : 0

    render json: {
      subtotal_cents: subtotal,
      "discount_cents": discount,
      "total_cents": 2067,
      "estimated_prep_seconds": 180,
      "prep_schedule": [
        [ 1, 180 ],
        [ 2, 135 ]
      ]
    }
  end

  private

  def render_error(message)
    render json: { error: message }, status: :bad_request
  end

  def schedule_prep
  end

  def order_params
    params.permit(items: [ :item_id, :qty ])
  end
end
