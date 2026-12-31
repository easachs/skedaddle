# frozen_string_literal: true

class PostsController < ApplicationController
  def index
    @posts = Post.published
                 .order(created_at: :desc)
                 .page(params[:page])
                 .per(12)
  end

  def show
    @post = Post.published.find(params[:id])
  end
end
