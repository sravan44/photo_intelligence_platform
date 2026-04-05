# frozen_string_literal: true

class Embedding < ApplicationRecord
  VECTOR_DIM = 1536

  belongs_to :photo

  has_neighbors :vector

  validates :vector, presence: true
end
