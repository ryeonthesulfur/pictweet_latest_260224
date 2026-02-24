class CommentsController < ApplicationController
    def create
        Comment.create(comment_params)
        redirect_to "/tweets/#{params[:tweet_id]}"
    end


    private

    def comment_params
        params.require(:comment).permit(:text).merge(tweet_id: params[:tweet_id], user_id: current_user.id)
    end


end
