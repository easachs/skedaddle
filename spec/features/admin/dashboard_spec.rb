# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Active Admin Dashboard' do
  describe 'admin' do
    before { sign_in(create(:user, admin: true)) && visit(admin_root_path) }

    describe 'content' do
      it 'has welcome message' do
        expect(page).to have_content('Welcome to Active Admin.')
      end
    end

    describe 'links' do
      it 'has link to dashboard' do
        expect(page).to have_selector(:link, 'Dashboard')
      end

      it 'has link to posts' do
        expect(page).to have_selector(:link, 'Posts')
      end
    end
  end

  describe 'unauthorized' do
    before { sign_in(create(:user)) && visit(admin_root_path) }

    it 'gets redirected, with an explanation' do
      expect(page).to have_current_path(root_path).and have_content("This isn't yours.")
    end
  end
end
