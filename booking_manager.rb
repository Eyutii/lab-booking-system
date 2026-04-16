require_relative "booking"
require_relative "constants"

class BookingManager
  def initialize
    @bookings = []
  end

  def create_booking(user:, resource:)
    booking = Booking.new(user: user, resource: resource)
    @bookings << booking
    booking
  end

  def all_bookings
    @bookings.dup
  end

  def active_bookings
    @bookings.select(&:active?)
  end

  def available_resources(resources)
    resources.select(&:available?)
  end

  def bookings_by_user(user)
    @bookings.select { |b| b.user == user }
  end
end