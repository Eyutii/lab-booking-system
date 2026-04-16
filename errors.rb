class BookingError < StandardError; end
class ResourceUnavailableError < BookingError; end
class UnauthorizedBookingError < BookingError; end
class InvalidCancellationError < BookingError; end