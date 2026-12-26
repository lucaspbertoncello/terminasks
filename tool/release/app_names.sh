# The names of the app that the packages of Linux and Mac, and the scripts that
# prove them, need. A build for tests, whose version is 0.0.0, has names of its
# own. They repeat what is in lib/domain/version/app_build.dart, in
# linux/CMakeLists.txt, in linux/runner/my_application.cc and in
# macos/Runner/Configs/AppInfo.xcconfig: test/tool/smoke/app_names_test.dart
# compares them.
#
# Usage: . tool/release/app_names.sh <version>
# Leaves:
#   PACKAGE         the package of Linux, its folder in /opt and its command
#   TITLE           the title of the window, the entry in the menu of Linux and,
#                   on the Mac, the app itself: two with one name would not fit
#                   in the same folder
#   DATA_NAME       the folder of the data
#   APPLICATION_ID  what tells its windows on Linux, and the app itself on the Mac:
#                   tool/release/build_app.sh gives it to a build for tests
# shellcheck shell=bash disable=SC2034

case ${1:?expected the version of the app} in
  # Something may come after the three numbers, as in 0.0.0+7.
  0.0.0 | 0.0.0[!0-9]*)
    PACKAGE=terminasks-teste
    TITLE='terminasks (teste)'
    DATA_NAME=terminasks-teste
    APPLICATION_ID=dev.terminasks.terminasks.teste
    ;;
  *)
    PACKAGE=terminasks
    TITLE=terminasks
    DATA_NAME=terminasks
    APPLICATION_ID=dev.terminasks.terminasks
    ;;
esac
