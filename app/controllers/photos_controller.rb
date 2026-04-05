# frozen_string_literal: true

class PhotosController < ApplicationController
  before_action :authenticate_api_user!

  def index
    page = params[:page].to_i
    page = 0 if page.negative?
    per = [[params.fetch(:per, 25).to_i, 100].min, 1].max
    scope = Photo.order(created_at: :desc).limit(per).offset(page * per)

    render json: scope.map { |p| PhotoDecorator.new(p).as_json }
  end

  def similar
    results = Search::SimilaritySearch.call(
      photo_id: params.require(:photo_id),
      limit: params.fetch(:limit, 10).to_i
    )
    render json: results
  end
end
