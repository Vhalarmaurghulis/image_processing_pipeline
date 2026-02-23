class ImageProcessJob < ApplicationJob
  queue_as :background

  # At most 1 thumbnail job per image at a time. Second job for same image blocks until first finishes (or duration expires).
  limits_concurrency to: 1, key: ->(image_id) { image_id }, duration: 5.minutes

  class UnprocessableImageError < StandardError; end

  discard_on UnprocessableImageError
  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(image_id)
    image = Image.find_by(id: image_id)
    raise UnprocessableImageError, "Image #{image_id} not found or has no file" unless image&.file&.attached?

    image.file.blob.open do |input_file|
      thumb = ImageProcessing::MiniMagick
        .source(input_file)
        .resize_to_limit(300, 300)
        .call

      thumb.rewind
      image.thumbnail.attach(
        io: thumb,
        filename: "thumb_#{image.file.filename}",
        content_type: image.file.content_type
      )
    end
  end
end
