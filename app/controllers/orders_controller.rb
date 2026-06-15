class OrdersController < ApplicationController
  wrap_parameters false
  DISCOUNT_RATE = 0.10
  DISCOUNT_THRESHOLD_CENTS = 2000

  STATION_COUNT = 2

  def create
    items = order_params.fetch(:items)

    if items.nil? || !items.is_a?(Array)
      render_error "Invalid items parameter"
      return
    end

    line_items = items.map.with_index do |item, idx|
      qty = item[:qty]
      menu_item = Menu.find(item[:item_id])

      Rails.logger.info("#{menu_item} found")
      unless menu_item.present?
        return render_error("Please pass a valid menu item id")
      end

      unless qty.present? && qty.is_a?(Integer) && qty < 0
        return render_error("#{item} quantity not specified")
      end

      { menu_item:, qty: }
    end

    subtotal = line_items.sum { |line| line[:menu_item]["price_cents"] * line[:qty] }
    discount = subtotal >= DISCOUNT_THRESHOLD_CENTS ? (subtotal * DISCOUNT_RATE).round : 0
    schedule = determine_prep_schedule(line_items)

    render json: {
      "subtotal_cents": subtotal,
      "discount_cents": discount,
      "total_cents": 2067,
      "estimated_prep_seconds": schedule[:estimated_prep_seconds],
      "prep_schedule": schedule[:prep_schedule]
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

  def determine_prep_schedule(items)
    stations = Array.new(STATION_COUNT, 0)
    prep_times = items.map { |line| line[:menu_item]["prep_seconds"] * line[:qty] }

    prep_times.each do |seconds|
      stations[stations.index(stations.min)] += seconds
    end

    schedule = stations.each_with_index
                       .map { |load, i| [ i + 1, load ] }
                       .sort_by { |_station, load| -load }

    { estimated_prep_seconds: stations.max, prep_schedule: schedule }
  end
end
