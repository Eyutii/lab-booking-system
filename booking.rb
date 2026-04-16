require_relative "errors"
require_relative "constants"

class Booking
  attr_reader :user, :resource, :status, :created_at

  def initialize(user:, resource:)
    raise UnauthorizedBookingError, "#{user.name} (role: #{user.role}) is not allowed to make bookings" unless user.can_book?
    raise ResourceUnavailableError, "#{resource.name} is already booked and cannot be reserved" unless resource.available?

    @user       = user
    @resource   = resource
    @status     = BookingStatus::ACTIVE
    @created_at = Time.now

    resource.assign_booking(self)
  end

  def active?
    @status == BookingStatus::ACTIVE
  end

  def cancelled?
    @status == BookingStatus::CANCELLED
  end

  def cancel
    raise InvalidCancellationError, "This booking is already cancelled" if cancelled?

    @status = BookingStatus::CANCELLED
    @resource.clear_booking
  end

  def to_s
    "Booking(#{@user.name} -> #{@resource.name}, status: #{@status}, created: #{@created_at.strftime('%H:%M:%S')})"
  end
end