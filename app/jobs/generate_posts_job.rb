# frozen_string_literal: true

# Writes and publishes the oldest draft post.
class GeneratePostsJob < ApplicationJob
  def perform
    post = Post.draft.order(:created_at).first
    content = GptService.blogpost([post.city, post.country].compact_blank.join(', ')) if post
    return unless content

    post.update!(title: "Discover #{post.city}", content:, published: true)
  end
end
