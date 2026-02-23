class ImagesController < ApplicationController
  def index
    @images = Image.order(created_at: :desc)
  end

  def show
    @image = Image.find(params[:id])
  end

  def new
    @image = Image.new
  end

  def create
    @image = Image.new
    @image.file.attach(image_params[:file])

    if @image.save
      ImageProcessJob.set(wait: 10.second).perform_later(@image.id)
      redirect_to @image, notice: "Image uploaded. Thumbnail is being generated..."
    else
      render :new, status: :unprocessable_entity
    end
  end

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

  def image_params
    params.require(:image).permit(:file)
  end
end
