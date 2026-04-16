require_relative "constants"

class User
  attr_reader :id, :name, :role

  def initialize(id:, name:, role:)
    @id   = id
    @name = name
    @role = role
  end

  def can_book?
    UserRoles::ALLOWED_TO_BOOK.include?(@role)
  end

  def to_s
    "User(##{@id} #{@name}, role: #{@role})"
  end
end