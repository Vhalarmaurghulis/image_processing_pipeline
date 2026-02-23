# Solid Queue lifecycle hooks (see https://github.com/rails/solid_queue)
# Run before Solid Queue starts — e.g. for logging or metrics.

Rails.application.config.after_initialize do
  SolidQueue.on_worker_start do |worker|
    Rails.logger.info "[SolidQueue] Worker started: #{worker.name}, queues: #{worker.queues.join(',')}"
  end
end
