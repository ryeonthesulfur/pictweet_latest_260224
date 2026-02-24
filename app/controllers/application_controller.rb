class ApplicationController < ActionController::Base
    before_action :configure_permitted_parameters, if: :devise_controller?

  private
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nickname])
  end

end




#「before_action :configure_permitted_parameters, if: :devise_controller?」の意味
#このコードは、Deviseコントローラーが呼び出されたときに、
#configure_permitted_parametersメソッドを実行することを指定しています。
#これにより、ユーザー登録やログインなどのDeviseのアクションで、追加のパラメータ（この場合は:nickname）を許可することができます。

#「devise_parameter_sanitizer.permit(:sign_up, keys: [:nickname])」の意味
#このコードは、Deviseのパラメータサニタイザーを使用して、ユーザー登録（:sign_up）時に、nicknameという属性を許可することを指定しています。
#このコードがないと、Deviseはデフォルトでemailやpasswordなどの基本的な属性しか許可しないため、nicknameを保存することができません。
#このコードは、Deviseを使用しているRailsアプリケーションで、ユーザー登録時に追加の属性を許可するための一般的な方法です。

#
# イメージ訳：
# 「Deviseコントローラーが呼び出されたか？よしじゃあ、ちょっとこれニックネームの許可だけ先に出させてね。」
# 
#
#
#
#
