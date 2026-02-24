class Tweet < ApplicationRecord
    belongs_to :user
    has_many :comments

     def self.search(search)
    if search != ""
      Tweet.where('text LIKE(?)', "%#{search}%")
    else
      Tweet.all
    end
  end
end




=begin

【検索機能の正しいデータの流れ】

１．View (index.html.erb)
フォームに入力した値は、text_field :keyword と書いているため、
keyword という名前のパラメーター（params[:keyword]）として送信されます。
search_tweets_path は送信先のURL（/tweets/search）を指定しているだけです。


２．Routing (routes.rb)
get 'search' という設定により、「url: search_tweets_path」（/tweets/search）というURLへのアクセスが来たら、
「tweets_controller の search アクションを動かせ」 と指示を出します。


３．Controller (tweets_controller.rb) ← ここが重要！
コントローラーの search アクションが動きます。
ここで、ビューから送られてきた params[:keyword] を受け取り、
それを引数にしてモデルのメソッド Tweet.search(params[:keyword]) を呼び出します。


４．Model (tweet.rb)
ここでようやく def self.search(search) が呼ばれます。
コントローラーから渡された引数（入力された文字）が search 変数に入り、
where メソッドの "%#{search}%" の部分で使われます。

=end





