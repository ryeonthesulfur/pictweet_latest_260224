class UsersController < ApplicationController
    def show
        @user = User.find(params[:id])
        @nickname = @user.nickname
        @tweets = @user.tweets
    end
end






#「current_user.tweets」の仕組み
#UserモデルとTweetモデルの関係は「has_many :tweets」と「belongs_to :user」で定義されているため、
#Userモデルのヘルパーメソッドである「current_user」は、user_idを照らし合わせつつ、
#tweetsテーブルにあるレコード全体を指す「tweets」から該当するログイン中のユーザーが所有するすべてのツイートを取得することができます。




#@nickname = current_user.nickname
#@tweets = current_user.tweets

#☝のコードだと、ブラウザ画面でツイートの「投稿者」をクリックしたら、全部自分のマイページに飛んでしまう。
#パスの「users」がルーティングの「resources :users」に反応して、
#そこからこのshowアクションに飛ぶのだが、showアクション内がこうだと、
#「current_user」が働き、自分のニックネームとツイート内容をshow.html.erbに表示することになる。

#したがって、以下のように直す。

#@user = User.find(params[:id])
#@nickname = @user.nickname
#@tweets = @user.tweets

#こうすることで、「usersコントローラーのshowアクションに飛ぶときに、
#URLのidをもとにユーザーを特定して、そのユーザーのニックネームとツイート内容を表示する」という動きになる。

