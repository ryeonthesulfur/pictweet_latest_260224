require 'rails_helper'       #このファイルでは、RSpecを使って、UsersControllerのシステムスペックを記述しています。

RSpec.describe "Users", type: :system do
  before do
    @user = FactoryBot.build(:user)
  end
  context 'ユーザー新規登録ができるとき' do
  it '正しい情報を入力すればユーザー新規登録ができてトップページに移動する' do
  # トップページに移動する
  visit root_path
  # トップページにサインアップページへ遷移するボタンがあることを確認する
  expect(page).to have_content('新規登録')
  # 新規登録ページへ移動する
  visit new_user_registration_path
  # ユーザー情報を入力する
  fill_in 'Nickname', with: @user.nickname
  fill_in 'Email', with: @user.email
  fill_in 'Password', with: @user.password
  fill_in 'Password confirmation', with: @user.password_confirmation
  # サインアップボタンを押すとユーザーモデルのカウントが1上がることを確認する
  expect{
    find('input[name="commit"]').click
    sleep 1
  }.to change { User.count }.by(1)
  # トップページへ遷移することを確認する
  expect(page).to have_current_path(root_path)
  # カーソルを合わせるとログアウトボタンが表示されることを確認する
  expect(
    find('.user_nav').find('span').hover
  ).to have_content('ログアウト')
  # サインアップページへ遷移するボタンや、ログインページへ遷移するボタンが表示されていないことを確認する
  expect(page).to have_no_content('新規登録')
  expect(page).to have_no_content('ログイン')
end
end
context 'ユーザー新規登録ができないとき' do
 it '誤った情報ではユーザー新規登録ができずに新規登録ページへ戻ってくる' do
  # トップページに移動する
  visit root_path
  # トップページにサインアップページへ遷移するボタンがあることを確認する
  expect(page).to have_content('新規登録')
  # 新規登録ページへ移動する
  visit new_user_registration_path
  # ユーザー情報を入力する
  fill_in 'Nickname', with: ''
  fill_in 'Email', with: ''
  fill_in 'Password', with: ''
  fill_in 'Password confirmation', with: ''
  # サインアップボタンを押してもユーザーモデルのカウントは上がらないことを確認する
  expect{
    find('input[name="commit"]').click
    sleep 1
  }.to change { User.count }.by(0)
  # 新規登録ページへ戻されることを確認する
    expect(page).to have_current_path(new_user_registration_path)
end
end
end

RSpec.describe 'ログイン', type: :system do
  before do
    @user = FactoryBot.create(:user)
  end
  context 'ログインできるとき' do
    it '保存されているユーザーとの情報が一致すればログインできる' do
      # トップページに移動する
      visit root_path
      # トップページにログインページへ遷移するボタンが確認できる
      expect(page).to have_content('ログイン')
      # ログインページへ移動できる
      visit new_user_session_path
      # ユーザー情報を入力する
      fill_in 'Email', with: @user.email
      fill_in 'Password', with: @user.password
      # ログインボタンを押す
      find('input[name="commit"]').click
      # トップページへ遷移できる
      expect(page).to have_current_path(root_path)
      # カーソルを合わせるとログアウトボタンが確認できる
      expect(
        find('.user_nav').find('span').hover
      ).to have_content('ログアウト')
      # サインアップやログインへ遷移するボタンは表示されない
     expect(page).to have_no_content('新規登録')
     expect(page).to have_no_content('ログイン')
    end
  end
  context 'ログインできないとき' do
    it '保存されているユーザーとの情報が一致しないときはログインできない' do
      # トップページへ遷移する
      visit root_path
      # トップページにログイン画面に遷移するボタンが確認できる
      expect(page).to have_content('ログイン')
      # ログイン画面に遷移する
      visit new_user_session_path
      # ユーザー情報を入力する
      fill_in 'Email', with: ''
      fill_in 'Password', with: ''
      # ログインボタンを押すと
      find('input[name="commit"]').click
      # ログイン画面に戻される
      expect(page).to have_current_path(new_user_session_path)
    end
  end
end

    







=begin

ユーザー新規登録ができるとき
正しい情報を入力すればユーザー新規登録ができてトップページに移動する

・正しい情報を入力すればユーザー新規登録ができてトップページに移動できる
・トップページに移動できる
・トップページにサインアップページへ遷移するボタンが表示される
・新規登録ページへ移動できる
・ユーザー情報を入力できる
・サインアップボタンを押すとユーザーモデルのカウントが1上がる
・トップページへ遷移することを確認できる
・カーソルを合わせるとログアウトボタンが表示される
・サインアップページへ遷移するボタンや、ログインページへ遷移するボタンは表示されない



ユーザー新規登録ができないとき
誤った情報ではユーザー新規登録ができずに新規登録ページへ戻ってくる

・誤った情報ではユーザー新規登録ができずに新規登録ページへ戻ってくる
・トップページに移動する
・トップページにサインアップページへ遷移するボタンがある
・新規登録ページへ移動する
・ユーザー情報を入力する
・サインアップボタンを押してもユーザーモデルのカウントは上がらない
・新規登録ページへ戻される


**pageとは？**
pageは、Capybaraが提供する機能で、テスト中のブラウザの画面を表すオブジェクトです。
 pageを使うことで、テストコードの中で、ブラウザの画面に対して様々な操作や検証を行うことができます。
例えば、expect(page).to have_content('新規登録') は、
「今見ている画面に『新規登録』という文字が表示されているか？」という意味になります。


**have_contentとは？**
have_contentは、Capybaraが提供するマッチャーの一つで、
expect(page).to have_content('X')と記述すると、
visitで訪れたpageの中に、Xという文字列があるかどうかを判断するマッチャです。

指定したテキストが現在のページに存在するかどうかを検証するために使用されます。
例えば、expect(page).to have_content('新規登録') は、
「今見ている画面に『新規登録』という文字が表示されているか？」という意味になります。
これを使うことで、ユーザーが正しい情報を入力したときに、
正しいページが表示されているかどうかを確認することができます。


＊＊fill_inとは？＊＊
fill_inは、Capybaraが提供するメソッドの一つで、フォームの入力フィールドに値を入力するために使用されます。
例えば、fill_in 'Nickname', with: @user.nickname は、
「Nicknameというラベルが付いている入力フィールドに、@user.nicknameの値を入力してください」という意味になります。
これを使うことで、ユーザーがフォームに正しい情報を入力したときに、正しい値が入力されているかどうかを確認することができます。



**「find().click」とは？**
find().click は、Capybaraが提供するメソッドの一つで、
指定したセレクタに一致する要素を見つけてクリックするために使用されます。
例えば、find('input[name="commit"]').click は、
「name属性が'commit'であるinput要素を見つけてクリックしてください」という意味になります。
これを使うことで、ユーザーがサインアップボタンをクリックしたときに、正しいアクションが実行されるかどうかを確認することができます。


＊＊changeとは？＊＊
changeは、Capybaraが提供するマッチャーの一つで、
expect{ find('input[name="commit"]').click }.to change { User.count }.by(1) と記述すると、
「サインアップボタンをクリックしたときに、Userモデルのレコード数が1増えるか？」という意味になります。
これを使うことで、ユーザーがサインアップボタンをクリックしたときに、正しくユーザーモデルのレコードが増えるかどうかを確認することができます。



**have_current_pathとは？**
have_current_pathは、Capybaraが提供するマッチャーの一つで、
現在のURLが指定したパスと一致するかどうかを検証するために使用されます。
例えば、expect(page).to have_current_path(root_path) は、
「今見ている画面のURLがトップページのURLと同じか？」という意味になります。
これを使うことで、ユーザーが正しいページに遷移しているかどうかを確認することができます。  

「トップページへ遷移することを確認する」へ取り組みます。
新規登録が完了すると、自動的にトップページへリダイレクトされます。
したがって、今いるページのパスがトップページであることを確かめたいです。
その時に使用するものが、have_current_pathです。


＊＊have_no_contentとは？＊＊
have_no_contentは、Capybaraが提供するマッチャーの一つで、
expect(page).to have_no_content('X') と記述すると、
「今見ている画面に『X』という文字が表示されていないか？」という意味になります。
これを使うことで、ユーザーが正しい情報を入力したときに、
正しいページが表示されているかどうかを確認することができます。
例えば、expect(page).to have_no_content('新規登録') は、
「今見ている画面に『新規登録』という文字が表示されていないか？」という意味になります

=end