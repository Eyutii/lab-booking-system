require_relative "user"
require_relative "resource"
require_relative "booking"
require_relative "booking_manager"
require_relative "errors"

def divider(label = nil)
  puts "\n#{"=" * 50}"
  puts "  #{label}" if label
  puts "=" * 50
end

def step(msg)
  puts "\n>> #{msg}"
end

divider("LAB BOOKING SYSTEM - DEMO")

manager = BookingManager.new

divider("Step 1: Create Users")
alice = User.new(id: 1, name: "Alice", role: "student")
bob   = User.new(id: 2, name: "Bob",   role: "assistant")
carol = User.new(id: 3, name: "Carol", role: "admin")
puts alice, bob, carol

divider("Step 2: Create Resources")
microscope = Resource.new(id: 1, name: "Microscope", category: "lab")
projector  = Resource.new(id: 2, name: "Projector",  category: "av")
laptop     = Resource.new(id: 3, name: "Laptop",     category: "computing")
puts microscope, projector, laptop

divider("Step 3: Create a Valid Booking")
step "Alice books the Microscope..."
booking1 = manager.create_booking(user: alice, resource: microscope)
puts booking1
puts "Microscope available? #{microscope.available?}"

divider("Step 4: Attempt Conflicting Booking")
step "Bob also tries to book the Microscope (should fail)..."
begin
  manager.create_booking(user: bob, resource: microscope)
rescue ResourceUnavailableError => e
  puts "BLOCKED: #{e.message}"
end

divider("Step 5: Unauthorized User Attempt")
step "Carol (admin) tries to book the Projector (should fail)..."
begin
  manager.create_booking(user: carol, resource: projector)
rescue UnauthorizedBookingError => e
  puts "BLOCKED: #{e.message}"
end

divider("Step 6: Cancel Booking")
step "Alice cancels her Microscope booking..."
booking1.cancel
puts "Booking status: #{booking1.status}"
puts "Microscope available? #{microscope.available?}"

divider("Step 7: Resource Available Again")
step "Bob now books the Microscope successfully..."
booking2 = manager.create_booking(user: bob, resource: microscope)
puts booking2
puts "Microscope available? #{microscope.available?}"

divider("Step 8: Double-Cancel Guard")
step "Trying to cancel the already-cancelled booking (should fail)..."
begin
  booking1.cancel
rescue InvalidCancellationError => e
  puts "BLOCKED: #{e.message}"
end

divider("Step 9: BookingManager Summary")
booking3 = manager.create_booking(user: alice, resource: projector)

puts "\nAll active bookings:"
manager.active_bookings.each { |b| puts "  #{b}" }

puts "\nAll available resources:"
manager.available_resources([microscope, projector, laptop]).each { |r| puts "  #{r}" }

puts "\nAlice's bookings:"
manager.bookings_by_user(alice).each { |b| puts "  #{b}" }

divider("Demo Complete")