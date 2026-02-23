# Ruby variable types: Local, Instance, Class, Global
# Run with: ruby examples/variable_types_example.rb

# ============== GLOBAL ($) ==============
# Visible everywhere in the program
$app_name = "Image Pipeline"

def show_global
  puts "Global: #{$app_name}"
end

# ============== CLASS (@@) ==============
# Shared by the class and all its instances
class Image
  @@total_created = 0  # class variable

  def initialize(name)
    @name = name           # instance variable
    @@total_created += 1   # same counter for every Image
  end

  def show_instance
    puts "Instance @name: #{@name}"
  end

  def self.show_count
    puts "Class @@total_created: #{@@total_created}"
  end
end

# ============== INSTANCE (@) ==============
# Belongs to one object; each object has its own copy
class User
  def set_name(name)
    @name = name   # instance variable — lives on this User object
  end

  def greet
    puts "Instance @name: #{@name}"
  end
end

# ============== LOCAL (no prefix) ==============
# Only visible inside the current method or block
def example_local
  image = "photo.jpg"   # local — only inside this method
  count = 3
  puts "Local image: #{image}, count: #{count}"
  # image and count disappear when method ends
end

# ----- Run examples -----
puts "=== Global ==="
show_global

puts "\n=== Class variable (shared count) ==="
Image.new("a.jpg")
Image.new("b.jpg")
Image.show_count  # 2

puts "\n=== Instance variable (per object) ==="
img = Image.new("c.jpg")
img.show_instance

puts "\n=== Local variable (method scope only) ==="
example_local
# puts image  # would raise NameError — image doesn't exist here

puts "\n=== Instance in controller-style class ==="
user = User.new
user.set_name("Alice")
user.greet
