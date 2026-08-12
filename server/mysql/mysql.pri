HEADERS += \
    $$PWD/mysqlutils.h

SOURCES += \
    $$PWD/mysqlutils.cpp

# MySQL SDK 路径：优先使用环境变量 MYSQL_HOME（建议设置），
# 未设置时回退到本机默认安装目录。
MYSQL_HOME = $$(MYSQL_HOME)
isEmpty(MYSQL_HOME): MYSQL_HOME = D:/SQL/mysql-8.0.26-winx64/mysql-8.0.26-winx64
INCLUDEPATH += "$${MYSQL_HOME}/include"
LIBS += $${MYSQL_HOME}/lib/libmysql.dll
