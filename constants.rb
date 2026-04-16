module UserRoles
  STUDENT   = "student"
  ASSISTANT = "assistant"
  ADMIN     = "admin"

  ALLOWED_TO_BOOK = [STUDENT, ASSISTANT].freeze
end

module BookingStatus
  ACTIVE    = "active"
  CANCELLED = "cancelled"
end