require "test_helper"

module Api
  module V1
    module Admin
      class OnlineControllerTest < ActionDispatch::IntegrationTest
        setup do
          @admin = users(:admin)
          @token = @admin.sessions.create.token
        end

        test "returns active users and guest count" do
          user = users(:one)
          Rails.cache.write("online:users:#{user.id}", 1, expires_in: 300.seconds)
          Rails.cache.write("online:guests:123", 1, expires_in: 300.seconds)

          get "/api/v1/admin/online",
              headers: { "Authorization" => "Bearer #{@token}" }

          assert_response :success
          json = JSON.parse(response.body)
          assert_includes json['active_user_ids'], user.id
          assert_equal 1, json['guest_online_count']
        end

        test "requires admin authentication" do
          get "/api/v1/admin/online"
          assert_response :unauthorized
        end
      end
    end
  end
end 