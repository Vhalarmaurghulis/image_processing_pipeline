class ImageProcessJob < ApplicationJob
  queue_as :background

  # At most 1 thumbnail job per image at a time. Second job for same image blocks until first finishes (or duration expires).
  limits_concurrency to: 1, key: ->(image_id) { image_id }, duration: 5.minutes

  class UnprocessableImageError < StandardError; end # custom error class for when the image is not processable
  
  # Don't retry when the image or file is missing — it will never succeed.
  discard_on UnprocessableImageError # discard the job if the image is not processable
  # Simulate a long-running job (e.g. large image, complex processing). In production, this would be the actual processing time.
  sleep 8 # simulate a long-running job 
  # If the job fails (e.g. ImageMagick error, bad file), retry up to 3 times with 5 seconds between.
  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(image_id) # perform the job method
    image = Image.find_by(id: image_id) # find the image by id from the params and assign it to @image for the view
    raise UnprocessableImageError, "Image #{image_id} not found or has no file" unless image&.file&.attached? # raise an error if the image is not found or has no file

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
