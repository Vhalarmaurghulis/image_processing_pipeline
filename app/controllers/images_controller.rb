class ImagesController < ApplicationController
  def index
    @images = Image.order(created_at: :desc) #
  end

  def show
    @image = Image.find(params[:id]) # find the image by id from the params and assign it to @image for the view
  end

  def new
    @image = Image.new # create a new image record for the form
  end

  def create
    @image = Image.new # create a new image record
    @image.file.attach(image_params[:file]) # attach the file to the image record

    if @image.save
      ImageProcessJob.set(wait: 10.second).perform_later(@image.id)
      redirect_to @image, notice: "Image uploaded. Thumbnail is being generated..."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Enqueue thumbnail job for every image that has a file but no thumbnail yet.
  def process_missing
    count = 0
    Image.find_each do |image|
      next unless image.file.attached?
      next if image.thumbnail.attached?
      ImageProcessJob.perform_later(image.id)
      count += 1
    end
    redirect_to images_path, notice: "Enqueued #{count} thumbnail job(s). Refresh in a moment."
  end

  private

  def image_params # strong parameters to allow only the file attribute
    params.require(:image).permit(:file) # permit the file attribute for mass assignment
  end
end
