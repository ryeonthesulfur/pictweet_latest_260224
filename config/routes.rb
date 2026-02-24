Rails.application.routes.draw do
  devise_for :users
  root to: 'tweets#index'
  resources :tweets do
    resources :comments, only: :create
    collection do
      get 'search'
    end
  end
  resources :users, only: :show
end


#「root to: 'tweets#index'」とは、ルートURL（http://localhost:3000/）にアクセスしたときに、
#tweetsコントローラーのindexアクションが呼び出されることを意味します。
#つまり、ユーザーがトップページにアクセスしたときに、ツイートの一覧が表示されるようになります。

#「root to」とは、Railsのルーティングで、アプリケーションのルートURLにアクセスしたときに
#どのコントローラーとアクションを呼び出すかを指定するための記述です。
#「tweets#index」とは、tweetsコントローラーのindexアクションを指しています。

#「resources :tweets do ... end」とは、tweetsリソースに対して、標準的なRESTfulなルーティングを定義するための記述です。
#これにより、tweetsコントローラーのindex、show、new、create、edit、update、destroyアクションに対応するURLとHTTPメソッドが自動的に生成されます。
#例えば、GET /tweetsはindexアクションに対応し、POST /tweetsはcreateアクションに対応します。

#「resources :tweets」の「tweets」とは、コントローラーの名前を指しています。
#つまり、tweetsコントローラーに対して、RESTfulなルーティングを定義することを意味します。 
#



#「ルーティングネストの仕組み」
#ネストは入れ子のことで、あるリソースの中に別のリソースを入れて親子関係にし、
#これをURLで表現する仕組みのこと。

#「current_user」のような中継役メソッドは不要で、URLそのものが中継役の役割を果たす。

#誰が書いたのかはこれまで通り、「current_user」を使って取得する。
#どの投稿にコメントしたのかは、URLの中に「tweets/:tweet_id/comments」という形で表現される。

#ルーティングネストによって、親のIDが子のparamsに自動で書き込まれる仕組みが生まれる。
#コントローラー同士が直接やりとりするのではなく、URLを通じて情報が伝わるようになる。

#したがって、comments_controllerは、
#Railsが自動でURLから親のＩＤを抜き取ったものを、params[:tweet_id]としてキャッチする。



#「createアクションの起動タイミング」
#コメントボタンをクリックした瞬間にブラウザがRailsサーバーにリクエスト（HTTPメソッドはPOSTで、本文とURL）を送るため、
#Railsは、ついでで、tweet_idにツイート番号をセットし、createアクションに渡す。ここで起動する。

#
#
#
#

