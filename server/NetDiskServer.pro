QT = core

CONFIG += c++17 cmdline

# You can make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

SOURCES += \
        main.cpp

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

include(kernel/kernel.pri)
include(server/server.pri)
include(mysql/mysql.pri)

HEADERS += \
    pack.h

# 构建后自动复制 libmysql.dll 到 exe 所在目录（路径与 mysql.pri 保持一致）
win32 {
    BLD = $$replace(OUT_PWD, /, \\)
    MYSQL_HOME = $$(MYSQL_HOME)
    isEmpty(MYSQL_HOME): MYSQL_HOME = D:/SQL/mysql-8.0.26-winx64/mysql-8.0.26-winx64
    QMAKE_POST_LINK += $$quote(cmd /c copy /Y \"$${MYSQL_HOME}/lib/libmysql.dll\" \"$${BLD}\\debug\")
    QMAKE_POST_LINK += $$escape_expand(\n\t)$$quote(cmd /c copy /Y \"$${MYSQL_HOME}/lib/libmysql.dll\" \"$${BLD}\\release\")
}
