# frozen_string_literal: true

class PostsController < ApplicationController
  def index
    @posts = Post.published.recent.page(params[:page]).per(8)
  end

  def show
    @post = Post.published.includes(comments: :user).find(params[:id])
  end
end
