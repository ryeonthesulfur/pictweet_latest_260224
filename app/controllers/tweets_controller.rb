class TweetsController < ApplicationController
    before_action :set_tweet, only: [:edit, :show]
    before_action :move_to_index, except: [:index, :show]


    def index
        @tweets = Tweet.all.includes(:user).order("created_at DESC")
    end

    def new
        @tweet = Tweet.new
    end

    def create
        Tweet.create(tweet_params)
        redirect_to '/'
    end

    def edit
    end

    def update
        tweet = Tweet.find(params[:id])
        tweet.update(tweet_params)
        redirect_to root_path
    end


    def destroy
        tweet = Tweet.find(params[:id])
        tweet.destroy
        redirect_to root_path
    end



    def show
        @comment = Comment.new
        @comments = @tweet.comments.includes(:user)
    end



    private

    def tweet_params
        params.require(:tweet).permit(:text, :image).merge(user_id: current_user.id)
    end

    def set_tweet
        @tweet = Tweet.find(params[:id])
    end

    def move_to_index
    unless user_signed_in?
      redirect_to action: :index
    end
  end


end





#@tweet.commentsは、@tweetに紐づくコメントを全て取得するためのコード。
#@tweetは、set_tweetメソッドでTweet.find(params[:id])によって特定のツイートを取得している。
#そのため、@tweet.commentsは、その特定のツイートに関連するコメントを全て取得することになる。
#さらに、includes(:user)を使用することで、コメントに関連するユーザー情報も同時に取得し、N+1問題を回避している。




#「showアクションの@tweet.comments」について
#「.comments」メソッドは、TweetモデルとCommentモデルのアソシエーションによって提供されるもので、特定のツイートに関連するコメントを取得するために使用される。
#そのための紐づけは、Tweetモデルに「has_many :comments」と定義されていることで実現されている。
#このメソッドが実行された際、Railsは自動的にCommentモデルの中から、「tweet_id」を頼りに@tweetのidと一致するコメントをデータベースから検索し、関連するコメントを返す。


#出発点（親）: @tweet
#このインスタンスは自分のID（例: id: 5）を持っています。

#地図（モデルの定義）: Tweet モデル
#has_many :comments と書いてあることで、Railsは「コメントを探すときは、相手のテーブルにある tweet_id という列を見ればいいんだな」と理解します。

#到着点（子）: comments テーブル
#ここには、どのツイートに対するコメントかを記録する tweet_id カラムがあり、そこに 5 と書かれたデータたちが存在します。


#つまり
#@tweet.comments というコードは、Railsに対して
#**「私のID（@tweet.id）と同じ tweet_id を持っているやつらを全員連れてきて」**と命令しているのと同じです。






#「そもそもなぜ「tweet_id」を頼りにコメントを取得できるのか？」
#それは、TweetモデルとCommentモデルの間に「has_many :comments」というアソシエーションが定義されているからです。
#このアソシエーションは、Railsに対して「Tweetモデルは複数のCommentモデルを持っている」という関係を伝えます。
#この関係が定義されていることで、Railsは自動的にCommentモデルの中から、TweetモデルのIDと一致するtweet_idを持つコメントを検索し、関連するコメントを取得できるようになります。

#【Railsの脳内変換プロセス】
#あなたが Tweet モデルに has_many :comments と書いたとき、Railsは以下の手順で「探すべきカラム名」を決定します。
#
#「私は今、何モデルにいる？」 → Tweet モデルに書いてあるな。
#「じゃあ、相手（commentsテーブル）には、私の名前がついた外部キーがあるはずだ」 → クラス名 Tweet を小文字にして _id をつけたもの…… → 「よし、tweet_id を探そう！」
#これが「tweet_id」だと判断できる理由のすべてです。 もしクラス名が User なら user_id を探しますし、Post なら post_id を探します。「自分のクラス名 + _id」 がデフォルトのルールなのです。


#【情報のバケツリレー】
#すべての起点は、ユーザーが一覧画面などで**「そのツイートのリンク（詳細ボタンなど）をクリックしたこと」**にあります。
#情報のバケツリレーを整理すると、以下のようになります。
#クリック（起点） ユーザーが「ID: 5」のツイートをクリックする。 → ブラウザが URL /tweets/5 へアクセスする。
#ルーティング（受け付け） Railsが URL の /tweets/5 を見て、「あ、この 5 は :id のことだな」と判断する。 → params[:id] = 5 としてコントローラーに渡す。
#コントローラー（検索） set_tweet メソッドが Tweet.find(params[:id]) を実行する。 → つまり Tweet.find(5) が実行され、IDが5のデータが @tweet に入る。
#ビュー（表示・紐づけ） @tweet.comments が実行される。 → @tweet はさっき「ID: 5」として取得されたので、ここから「ID: 5」の情報が使われる。
#つまり、「URLにある数字（5）」 が巡り巡って、最終的に 「紐づけのためのID」 として使われているわけです。質問者さんの認識で完璧です！






#【ルーティングとアソシエーションの役割分担】
#ここがごっちゃになりやすいので、整理しましょう。

#１．ルーティング（ネスト）の仕事

#URL（/tweets/5/comments）を作る。
#URLから「5」を取り出して、コントローラーに params[:tweet_id] として渡す。
#ここまでが仕事です。データベースの中身やカラム名は知りません。


#２．アソシエーション（has_many）の仕事

#データベースに向かって「tweet_id が 5 のやつを持ってこい」と命令する。
#URLがどうなっているかは知りません。
#実験：もしルーティングがネストしていなかったら？
#仮に routes.rb のネストをやめても、@tweet.comments は正常に動きます。 なぜなら、データベースの中に tweet_id というカラムがあることと、モデルに has_many が書いてあることには変わりがないからです。

#ルーティングのネストはあくまで「Web上の住所（URL）」の話であり、@tweet.comments は「データベースの検索（SQL）」の話なので、判断基準が別物なんですね。







#「@comment = Comment.new」について
#@comment = Comment.newは、コメントの新規作成のためのインスタンスを生成している。
#このインスタンスは、コメントフォームで使用されることが多い。   
