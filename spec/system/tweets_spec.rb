require 'rails_helper'  #ユーザーがツイートを投稿することができることを確認するためのテストコード

RSpec.describe "ツイート投稿", type: :system do
  before do
    @user = FactoryBot.create(:user)
    @tweet_text = Faker::Lorem.sentence
    @tweet_image = Faker::Lorem.sentence
  end
  context 'ツイート投稿できるとき' do
    it 'ログインしたユーザーがツイート投稿できる' do
      # ログインする
      sign_in(@user)
      # 新規投稿のページに画面遷移するボタンが確認できる
      expect(page).to have_content('投稿する')
      # 新規投稿画面に遷移する
      visit new_tweet_path
      # フォームに入力する
      fill_in 'tweet_text', with: @tweet_text
      fill_in 'tweet_image', with: @tweet_image
      # 投稿ボタンを押すと、ツイートモデルのカウントが1上がることを確認する
      expect{
        find('input[name="commit"]').click
    sleep 1 }.to change { Tweet.count }.by(1)
      # 投稿後、トップページには投稿したツイートがあることが確認できる（画像）
      expect(page).to have_selector ".content_post[style='background-image: url(#{@tweet_image});']"
      # 投稿後、トップページには投稿したツイートがあることが確認できる（テキスト）
      expect(page).to have_content(@tweet_text)
    end
  end
  context 'ツイート投稿できないとき' do
    it 'ログインしていないユーザーは投稿できない' do
      # トップページに遷移する
      visit root_path
      # トップページには新規投稿画面に遷移するボタンがないことが確認できる。
      expect(page).to have_no_content('投稿する')
    end
  end
end

RSpec.describe 'ツイート編集', type: :system do
  before do
    @tweet1 = FactoryBot.create(:tweet)
    @tweet2 = FactoryBot.create(:tweet)
  end
  context 'ツイートを編集できるとき' do
    it 'ログインしたユーザーは自分が投稿したツイートを編集できる' do
      # ツイート1を投稿したユーザーでログインする
      sign_in(@tweet1.user)
      # ツイート1に「編集」へのリンクがあることを確認する
      expect(
        all('.more')[1].hover
        ).to have_link '編集', href: edit_tweet_path(@tweet1)
      # 編集ページに遷移する
      visit edit_tweet_path(@tweet1)
      # すでに投稿済みの内容がフォームに入っていることを確認する
      expect(page).to have_field('tweet_image', with: @tweet1.image)
      expect(page).to have_field('tweet_text', with: @tweet1.text)
      # 投稿内容を編集する
      fill_in 'tweet_image', with: "#{@tweet1.image}+編集した画像URL"
      fill_in 'tweet_text', with: "#{@tweet1.text}+編集したテキスト"
      # 編集してもTweetモデルのカウントは変わらないことを確認する
      expect{ 
        find('input[name="commit"]').click
        sleep 1
    }.to change { Tweet.count }.by(0)
      # トップページには先ほど編集した内容のツイートが存在することを確認する（画像）
      expect(page).to have_selector ".content_post[style='background-image: url(#{@tweet1.image}+編集した画像URL);']"
      # トップページには先ほど編集した内容のツイートが存在することを確認する（テキスト）
      expect(page).to have_content("#{@tweet1.text}+編集したテキスト")
    end
  end
  context 'ツイート編集ができないとき' do
    it 'ログインしたユーザーは自分以外が投稿したツイートの編集画面には遷移できない' do
      # ツイート1を投稿したユーザーでログインする
      sign_in(@tweet1.user)
      # ツイート2に「編集」へのリンクがないことを確認する
      expect(
        all('.more')[0].hover
      ).to have_no_link '編集', href: edit_tweet_path(@tweet2)
    end
    it 'ログインしていないとツイート編集画面には遷移できない' do
      # トップページにいる
      visit root_path
      # ツイート1に「編集」へのリンクがないことを確認する
      expect(
        all('.more')[1].hover
      ).to have_no_link '編集', href: edit_tweet_path(@tweet1)
      # ツイート2に「編集」へのリンクがないことを確認する
      expect(
        all('.more')[0].hover
      ).to have_no_link '編集', href: edit_tweet_path(@tweet2)
    end
  end
end


RSpec.describe 'ツイート削除', type: :system do
  before do
    @tweet1 = FactoryBot.create(:tweet)
    @tweet2 = FactoryBot.create(:tweet)
  end
  context 'ツイートを削除できるとき' do
    it 'ログインしたユーザーは自分が投稿したツイートを削除できる' do
      # ツイート１を投稿したユーザーでログインする
      sign_in(@tweet1.user)
      # ツイート1に「削除」へのリンクが確認できる
      expect(
        all('.more')[1].hover
      ).to have_link '削除', href: tweet_path(@tweet1)
      # 投稿を削除するとレコードの数が1減ることを確認する
      expect{
        all('.more')[1].hover.find_link('削除', href: tweet_path(@tweet1)).click
        sleep 1
    }.to change { Tweet.count }.by(-1)
      # トップページにはツイート1の内容が存在しないことを確認する（画像）
      expect(page).to have_no_selector ".content_post[style='background-image: url(#{@tweet1.image})']"
      # トップページにはツイート1の内容が存在しないことを確認する（テキスト）
      expect(page).to have_no_content(@tweet1.text)
    end
  end
  context 'ツイート削除ができないとき' do
    it 'ログインしたユーザーは自分以外が投稿したツイートを削除できない' do
      # ツイート1を投稿したユーザーでログインする
      sign_in(@tweet1.user)
      # ツイート2に「削除」へのリンクがないことを確認する
      expect(
        all('.more')[0].hover
      ).to have_no_link '削除', href: tweet_path(@tweet2)
    end
    it 'ログインしていないとツイート削除できない' do
      # トップページに遷移する
      visit root_path
      # ツイート1に「削除」へのリンクがないことが確認できる
      expect(
        all('.more')[1].hover
      ).to have_no_link '削除', href: tweet_path(@tweet1)
      # ツイート2に「削除」へのリンクがないことが確認できる
      expect(
        all('.more')[0].hover
      ).to have_no_link '削除', href: tweet_path(@tweet2)
    end
  end
end


RSpec.describe 'ツイート詳細', type: :system do
  before do
    @tweet = FactoryBot.create(:tweet)
  end
  it 'ログインしたユーザーはツイートの詳細ページに遷移してコメント投稿欄が表示される' do
    # ログインする
    visit new_user_session_path
    fill_in 'Email', with: @tweet.user.email
    fill_in 'Password', with: @tweet.user.password
    find('input[name="commit"]').click
    expect(page).to have_current_path(root_path)
    # ツイートに「詳細」へのリンクが確認できる
    expect(
      all('.more')[0].hover
    ).to have_link '詳細', href: tweet_path(@tweet)
    # 詳細ページに遷移する
    visit tweet_path(@tweet)
    # 詳細ページにツイート内容が含まれているのが確認できる
    expect(page).to have_selector ".content_post[style='background-image: url(#{@tweet.image});']"
    expect(page).to have_content(@tweet.text)
    # コメント用のフォームが存在する
    expect(page).to have_selector 'form'
  end
  it 'ログインしていないユーザーはツイートの詳細ページに遷移してもコメント投稿欄が表示されない' do
    # トップページに移動する
    visit root_path
    # ツイートに「詳細」へのリンクが確認できる
    expect(
      all('.more')[0].hover
    ).to have_link '詳細', href: tweet_path(@tweet)
    # 詳細ページに遷移する
    visit tweet_path(@tweet)
    # 詳細ページにツイート内容が含まれているのが確認できる
    expect(page).to have_selector ".content_post[style='background-image: url(#{@tweet.image});']"
    expect(page).to have_content(@tweet.text)
    # コメント用のフォームが存在しない
      expect(page).to have_no_selector 'form'
    # 「コメントの投稿には新規登録が／ログインが必要です」が表示されていることを確認する
    expect(page).to have_content 'コメントの投稿には新規登録/ログインが必要です'
  end
end 






=begin

＊＊「@tweet_image」と「@tweet.image」の違い＊＊

１．@tweet_image
出どころ: テストコード内で Faker を使って作ったただの文字列（変数）。
役割: 「これからフォームに入力するための材料」。

ここではまだツイートは保存されていません。「これからこの文字と画像をフォームに入力しよう」という準備段階のデータです。 
そのため、テストの最後で「さっき入力に使った @tweet_image という変数の内容が、画面に表示されていますか？」という確認に使っています。
　　　　　　　　

２．@tweet.image
出どころ: FactoryBot で作成し、データベースに保存されたTweetモデル（インスタンス）の中身。
役割: 「すでにデータベースに保存されている完成品」。

ここでは @tweet という**モデル（データベースのレコード）**がすでに存在しています。 
そのため、「データベースに入っている @tweet の image カラムの値（@tweet.image）が、画面に表示されていますか？」という確認に使っています。




＊＊「find('input[name="commit"]').click」とは？＊＊

「送信ボタンを見つけてクリックする」という動作です。

１．「find(...)」
Capybara（キャピバラ）というテスト用ツールのメソッドです。
HTMLページの中から、指定した条件に合う要素（タグ）を1つ探し出します。

２．'input[name="commit"]'
探す条件を指定しています。
Railsで form_with などを使ってフォームを作成すると、
送信ボタン（「ログイン」や「投稿する」ボタン）は通常、以下のようなHTMLとして生成されます。

　　　　　<input type="submit" name="commit" value="ログイン" ... >

この name="commit" という属性がついている <input> タグを探しています。つまり、送信ボタンのことです。

３．「.click」
見つけた要素（送信ボタン）をクリックします。これにより、フォームの内容がサーバーに送信されます。

―――――――――――――――

４．find('タグ名[属性名="値"]')

【具体例】
# name属性が "commit" の inputタグ（送信ボタンなど）
find('input[name="commit"]')

# type属性が "submit" の inputタグ
find('input[type="submit"]')

# value属性が "ログイン" の inputタグ
find('input[value="ログイン"]')

# href属性（リンク先）が "/tweets/new" の aタグ
find('a[href="/tweets/new"]')

# data-testid属性（テスト用に自分でつけた属性）で探す場合
find('div[data-testid="tweet-list"]')

―――――――――――――――――
５．find('#ID名')

【具体例】
# id="tweet_text" の要素
find('#tweet_text')

# id="header" の要素
find('#header')

―――――――――――――――――――――
６．find('.クラス名')

【具体例】
# class="content_post" の要素
find('.content_post')

# class="btn-primary" の要素
find('.btn-primary')

―――――――――――――――――――――――――――――
７．find('タグ名.クラス名')
# タグとクラス
find('タグ名.クラス名')

# 複数の属性
find('タグ名[属性1="値"][属性2="値"]')


【具体例】
# divタグで、かつ class="content_post" のもの
find('div.content_post')

# inputタグで、type="submit" かつ value="保存" のもの
find('input[type="submit"][value="保存"]')

―――――――――――――――――――
８．find('親要素 子要素')

【具体例】
# class="more" の中にある aタグ（リンク）
find('.more a')

# formタグの中にある class="btn"
find('form .btn')




＊＊「expect(page).to have_current_path(root_path)」とは＊＊

この行は、**「現在のページがトップページであることを確認する」**というテスト（検証）です。

１．expect(...)
RSpec（アールスペック）の基本的な書き方で、「〜であることを期待する」というテストの宣言です。

２．page
Capybaraが操作している現在のブラウザのページ全体を表すオブジェクトです。

３．.to
expect と後ろのマッチャ（検証条件）をつなぐ言葉です。「〜になること」という意味です。

４．have_current_path(...)
「現在のURL（パス）が、指定したものと一致しているか」を確認するマッチャ（検証メソッド）です。

５．root_path
Railsのルートヘルパーです。config/routes.rb で設定されたルート（トップページ、通常は /）のパスを返します。



**have_selectorとは？**
have_selectorは、Capybaraが提供するマッチャーの一つで、
HTML要素が特定のセレクタにマッチするかどうかを確認するために使用されます。

例えば、投稿した画像が表示されているか確認できます。
have_selector ".content_post[style='background-image: url(#{@tweet_image});']" は、
ページ内に class="content_post" で、style属性に background-image: url(#{@tweet_image}); を持つ要素が存在するかどうかを確認しています。
このように、have_selectorを使うことで、
特定のHTML構造や属性を持つ要素がページ内に存在するかをテストできます。


**have_linkとは？**
「expect('要素').to have_link 'ボタンの文字列', href: 'リンク先のパス'」と記述することで、
要素の中に当てはまるリンクがあることを確認できます。
例えば、「expect(page).to have_link '投稿する', href: new_tweet_path」はa要素に対して用います。


**have_no_linkとは？**
have_linkの逆で、当てはまるリンクがないことを確認します。
「expect('要素').to have_no_link 'ボタンの文字列', href: 'リンク先のパス'」と記述することで、
要素の中に当てはまるリンクがないことを確認できます。


**「all」とは？**
all('クラス名')でpageに存在する同名のクラスを持つ要素をまとめて取得できます。
そしてall('クラス名')[0]のように添字を加えることで「◯番目のmoreクラス」を取得できます。

allは、Capybaraが提供するメソッドの一つで、指定したセレクタにマッチするすべての要素を配列で返します。
例えば、all('.content_post')は、class="content_post"を持つすべての要素を配列で返します。
このように、allを使うことで、ページ内の複数の要素をまとめて操作したり、検証したりすることができます。


**have_fieldとは？**
inputやtextareaなどのフォーム要素が存在するかを確認するマッチャです。
have_fieldは、Capybaraが提供するマッチャーの一つで、フォームの入力フィールドが特定の値を持っているかどうかを確認するために使用されます。
例えば、expect(page).to have_field 'tweet_text', with: @tweet1.text は、name属性が'tweet_text'の入力フィールドが、@tweet1.textの値を持っているかどうかを確認しています。
このように、have_fieldを使うことで、フォームの入力フィールドが正しい値を持っているかどうかをテストできます。



① all('.more')
意味: ページ全体から、class="more" がついている要素をすべて探してきます。
解説: find('.more') だと最初の1個しか見つけませんが、all を使うことで、
ページにあるツイート全部の「moreボタン」をリスト（配列）として取得します。



② [1]
意味: 取得したリストの中から、2番目の要素を選びます。
解説: プログラミングでは数字を 0 から数えます。

[0]：1番目の要素（最新の投稿 ＝ @tweet2）
[1]：2番目の要素（その前の投稿 ＝ @tweet1）

なぜ2番目？: テストの before ブロックで、@tweet1 → @tweet2 の順に作成しました。
通常、投稿一覧は「新しい順」に表示されるため、画面上では @tweet2 が上、@tweet1 がその下（2番目）になります。
このテストでは @tweet1 を編集したいので、[1] を指定しています。


③ .hover
意味: その要素の上にマウスカーソルを**乗せる（ホバーする）**動作をします。
解説: 多くのアプリでは、「編集」や「削除」ボタンは最初隠れていて、
詳細メニュー（...のようなアイコン）にマウスを乗せたときに初めて表示される仕組みになっています。
そのため、クリックする前にまず hover してメニューを表示させる必要があります。


=end