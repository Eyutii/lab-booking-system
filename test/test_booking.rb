require "minitest/autorun"
require_relative "../user"
require_relative "../resource"
require_relative "../booking"
require_relative "../booking_manager"
require_relative "../errors"

class BookingTest < Minitest::Test
  def setup
    @student   = User.new(id: 1, name: "Mahi",  role: "student")
    @assistant = User.new(id: 2, name: "Omar",  role: "assistant")
    @admin     = User.new(id: 3, name: "Carol", role: "admin")
    @resource  = Resource.new(id: 1, name: "Microscope", category: "lab")
    @resource2 = Resource.new(id: 2, name: "Projector",  category: "av")
  end

  def test_booking_an_available_resource_creates_active_booking
    booking = Booking.new(user: @student, resource: @resource)
    assert_equal "active", booking.status
    assert_equal @student,  booking.user
    assert_equal @resource, booking.resource
  end

  def test_booking_an_available_resource_marks_it_unavailable
    Booking.new(user: @student, resource: @resource)
    refute @resource.available?
  end

  def test_booking_an_unavailable_resource_raises_error
    Booking.new(user: @student, resource: @resource)
    assert_raises(ResourceUnavailableError) do
      Booking.new(user: @assistant, resource: @resource)
    end
  end

  def test_cancelling_a_booking_changes_status_to_cancelled
    booking = Booking.new(user: @student, resource: @resource)
    booking.cancel
    assert_equal "cancelled", booking.status
  end

  def test_cancelling_a_booking_makes_resource_available_again
    booking = Booking.new(user: @student, resource: @resource)
    refute @resource.available?
    booking.cancel
    assert @resource.available?
  end

  def test_only_allowed_roles_can_create_bookings
    assert_raises(UnauthorizedBookingError) do
      Booking.new(user: @admin, resource: @resource)
    end
  end

  def test_student_and_assistant_can_book
    b1 = Booking.new(user: @student,   resource: @resource)
    b2 = Booking.new(user: @assistant, resource: @resource2)
    assert_equal "active", b1.status
    assert_equal "active", b2.status
  end

  def test_cancelling_already_cancelled_booking_raises_error
    booking = Booking.new(user: @student, resource: @resource)
    booking.cancel
    assert_raises(InvalidCancellationError) { booking.cancel }
  end

  def test_resource_can_be_rebooked_after_cancellation
    booking = Booking.new(user: @student, resource: @resource)
    booking.cancel
    new_booking = Booking.new(user: @assistant, resource: @resource)
    assert_equal "active", new_booking.status
  end

  def test_booking_records_created_at_timestamp
    before  = Time.now
    booking = Booking.new(user: @student, resource: @resource)
    after   = Time.now
    assert_operator booking.created_at, :>=, before
    assert_operator booking.created_at, :<=, after
  end

  def test_manager_tracks_all_active_bookings
    manager = BookingManager.new
    b1 = manager.create_booking(user: @student,   resource: @resource)
    b2 = manager.create_booking(user: @assistant, resource: @resource2)
    assert_equal [b1, b2], manager.active_bookings
  end

  def test_manager_active_bookings_excludes_cancelled
    manager = BookingManager.new
    b1 = manager.create_booking(user: @student, resource: @resource)
    manager.create_booking(user: @assistant, resource: @resource2)
    b1.cancel
    assert_equal 1, manager.active_bookings.length
  end

  def test_manager_available_resources
    manager = BookingManager.new
    manager.create_booking(user: @student, resource: @resource)
    assert_equal [@resource2], manager.available_resources([@resource, @resource2])
  end
end