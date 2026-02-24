require 'rails_helper'

RSpec.describe Tweet, type: :model do
  before do
    @tweet = FactoryBot.build(:tweet)
  end

  describe 'ツイートの保存' do
    context 'ツイート投稿ができるとき' do
      it '画像とテキストを投稿できる' do
        expect(@tweet).to be_valid
      end
      it 'テキストのみで投稿できる' do
        @tweet.image = ''
        expect(@tweet).to be_valid
      end
    end
    context 'ツイート投稿できないとき' do
      it 'テキストが空では投稿できない' do
        @tweet.text = ''
        @tweet.valid?
        expect(@tweet.errors.full_messages).to include("Text can't be blank")
      end
      it 'ユーザーと紐づいていなければ投稿できない' do
        @tweet = FactoryBot.build(:tweet, user: nil)
        @tweet.valid?
        expect(@tweet.errors.full_messages).to include("User must exist")
      end
    end
  end
end



=begin

type: :model:
モデル（データベースやバリデーション）のテスト用。
「データが正しく保存されるか？」などをチェックします。


before ブロックで実行される FactoryBot.build(:tweet) は、
裏側で以下のことを行っています。

Userを作る（DBに保存する）
Tweetを作る（Userと紐付ける）


＊＊FactoryBotのbuildとは？＊＊
FactoryBot.build(:tweet) は、ActiveRecordのnewメソッドと同様の動きをします。
つまり、新しいインスタンス（オブジェクト）を作成します。
Tweetのインスタンスを作成しますが、データベースには保存しません。
このため、テストの内容によっては、データベースに保存する必要がある場合は FactoryBot.create(:tweet) を使用する必要があります。


＊＊buildとcreateの違い＊＊
FactoryBot.build(:tweet) は、Tweetのインスタンスを作成しますが、データベースには保存しません。
一方、FactoryBot.create(:tweet) は、Tweetのインスタンスを作成し、さらにデータベースに保存します。
この違いは、テストの内容によって使い分ける必要があります。

例えば、Tweetの保存に関するテストを行う場合は、実際にデータベースに保存する必要があるため、createを使用します。
逆に、保存前の状態をテストしたい場合は、buildを使用してインスタンスを作成するだけで十分です。







　　　以下、復習用の解説です。必要に応じてご参照ください。

＊＊ActiveRecordのnewとは＊＊
ActiveRecordのnewは、モデルの新しいインスタンスを作成しますが、データベースには保存しません。
例えば、User.new(name: "Alice") は、新しいUserのインスタンスを作成しますが、データベースには保存しません。
このため、テストの内容によっては、データベースに保存する必要がある場合は User.create(name: "Alice") を使用する必要があります。


＊＊ActiveRecordのcreateとは＊＊
ActiveRecordのcreateは、モデルの新しいインスタンスを作成し、さらにデータベースに保存します。
例えば、User.create(name: "Alice") は、新しいUserのインスタンスを作成し、さらにデータベースに保存します。
このため、テストの内容によっては、データベースに保存する必要がある場合は User.create(name: "Alice") を使用する必要があります。

=end

