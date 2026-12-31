# frozen_string_literal: true

class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_post

  def create
    comment = @post.comments.build(params.require(:comment).permit(:content))
    comment.user = current_user
    comment.save ? redirect_to(@post, status: :see_other) : redirect_with_message(path: @post)
  end

  def destroy
    @post.comments.find_by!(id: params[:id], user: current_user).destroy!
    redirect_to @post, status: :see_other
  end

  private

  def set_post = @post = Post.published.find(params[:post_id])
end
