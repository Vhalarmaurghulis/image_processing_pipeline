class ApplicationJob < ActiveJob::Base
  # Report job errors to Rails (e.g. for Sentry, Rollbar). See Solid Queue README.
  rescue_from(Exception) do |exception|
    Rails.error.report(exception)
    raise exception
  end

  # Automatically retry jobs that encountered a deadlock
  # retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError
end
