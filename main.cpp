#include <QtWidgets>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtSql>
#include <QQuickWindow>
#include <windows.h>
#include <wtsapi32.h>

class Host : public QObject, public QAbstractNativeEventFilter {
 Q_OBJECT
 QSettings prefs;
 QSystemTrayIcon tray;
 QMenu menu;
 QAction *openAction, *pauseAction, *exitAction;
 QSqlDatabase db;
 HWND handle=nullptr;
 bool locked=false;
 static quint64 now(){
    ULONGLONG t=0;
    QueryUnbiasedInterruptTime(&t);
    return t/10000;
 }
 quint64 previous=now();
 QTimer pulse;
public:
 Host(QString path):prefs(path+"/prefs.ini",QSettings::IniFormat),tray(QApplication::windowIcon()){
    db=QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(path+"/history.db");
    if(!db.open() || !QSqlQuery().exec("CREATE TABLE IF NOT EXISTS days(day TEXT PRIMARY KEY,n INTEGER)"))
        qFatal("SQLite unavailable");
    openAction=menu.addAction("Help My Back",this,&Host::bring);
    pauseAction=menu.addAction("Pause",this,&Host::toggle);
    exitAction=menu.addAction("Exit",qApp,&QApplication::quit);
    tray.setContextMenu(&menu);
    tray.setToolTip("Help My Back");
    connect(&tray,&QSystemTrayIcon::activated,this,[this](auto reason){
       if(reason==QSystemTrayIcon::Trigger || reason==QSystemTrayIcon::DoubleClick) emit bring();
    });
    connect(&tray,&QSystemTrayIcon::messageClicked,this,&Host::bring);
    connect(&pulse,&QTimer::timeout,this,[this]{
       auto t=now();
       if(!locked && t-previous>=1000){
          int seconds=(t-previous)/1000;
          previous+=seconds*1000;
          emit tick(seconds);
       }
    });
    pulse.setTimerType(Qt::PreciseTimer);
 }
 void start(QWindow *w){
    handle=(HWND)w->winId();
    WTSRegisterSessionNotification(handle,NOTIFY_FOR_THIS_SESSION);
    qApp->installNativeEventFilter(this);
    tray.show();
    previous=now();
    pulse.start(1000);
 }
 ~Host(){
    qApp->removeNativeEventFilter(this);
    if(handle) WTSUnRegisterSessionNotification(handle);
    tray.hide(); db.close();
 }
 bool nativeEventFilter(const QByteArray&,void *p,qintptr*) override{
    MSG *m=(MSG*)p;
    if(m->message==WM_WTSSESSION_CHANGE){
      if(m->wParam==WTS_SESSION_LOCK) {locked=true;emit suspended();}
      if(m->wParam==WTS_SESSION_UNLOCK){previous=now();locked=false;}
    }
    return false;
 }
 Q_INVOKABLE void labels(bool en,bool paused){
    pauseAction->setText(paused?(en?"Resume":"Tiếp tục"):(en?"Pause":"Tạm dừng"));
    exitAction->setText(en?"Exit":"Thoát");
 }
 Q_INVOKABLE void notify(QString s){tray.showMessage("Help My Back",s,QSystemTrayIcon::Information,7000);}
 Q_INVOKABLE bool full(){
    HWND h=GetForegroundWindow();
    DWORD pid=0; GetWindowThreadProcessId(h,&pid);
    if(!h||pid==GetCurrentProcessId()||h==GetShellWindow()||h==GetDesktopWindow())return false;
    wchar_t cls[128]={};GetClassNameW(h,cls,128);
    if(QString::fromWCharArray(cls)=="WorkerW")return false;
    RECT r; MONITORINFO info{sizeof(info)};
    if(!GetWindowRect(h,&r)||!GetMonitorInfoW(MonitorFromWindow(h,MONITOR_DEFAULTTONEAREST),&info))return false;
    auto m=info.rcMonitor;
    return r.left<=m.left&&r.top<=m.top&&r.right>=m.right&&r.bottom>=m.bottom;
 }
 Q_INVOKABLE QString load(){return prefs.value("config","{}").toString();}
 Q_INVOKABLE void save(QString json){prefs.setValue("config",json);prefs.sync();}
 Q_INVOKABLE bool autorun(int v){
    QSettings r("HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run",QSettings::NativeFormat);
    QString line="\""+QDir::toNativeSeparators(qApp->applicationFilePath())+"\" --tray";
    if(v==1)r.setValue("HelpMyBack",line);
    if(v==0)r.remove("HelpMyBack");
    return r.value("HelpMyBack").toString()==line;
 }
 Q_INVOKABLE QStringList selectFiles(bool sound){
    auto files=QFileDialog::getOpenFileNames(nullptr,"Help My Back","",sound?"Audio (*.mp3 *.wav *.ogg *.flac)":"Media (*.jpg *.jpeg *.png *.webp *.gif *.mp4)");
    QStringList urls;
    for(auto &f:files)urls<<QUrl::fromLocalFile(f).toString();
    return urls;
 }
 Q_INVOKABLE QString name(QUrl u){return u.fileName();}
 Q_INVOKABLE QString color(QString c){
    QColor chosen=QColorDialog::getColor(QColor(c));
    return chosen.isValid()?chosen.name():c;
 }
 Q_INVOKABLE QStringList fonts(){return QFontDatabase::families();}
 Q_INVOKABLE void record(){
    QSqlQuery q;
    q.prepare("INSERT INTO days VALUES(?,1) ON CONFLICT(day) DO UPDATE SET n=n+1");
    q.addBindValue(QDate::currentDate().toString(Qt::ISODate));q.exec();
 }
 Q_INVOKABLE QVariantList week(int offset){
    auto d=QDate::currentDate();
    d=d.addDays(1-d.dayOfWeek()-7*offset);
    QVariantList result;
    for(int i=0;i<7;i++){
       QSqlQuery q;
       q.prepare("SELECT n FROM days WHERE day=?");
       q.addBindValue(d.addDays(i).toString(Qt::ISODate));q.exec();
       result.append(q.next()?q.value(0).toInt():0);
    }
    return result;
 }
signals:
 void tick(int seconds);
 void bring();
 void toggle();
 void suspended();
};

int main(int argc,char**argv){
 QApplication app(argc,argv);
 app.setApplicationName("Help My Back");
 app.setWindowIcon(QIcon(":/icon.ico"));
 app.setQuitOnLastWindowClosed(false);
 bool test=app.arguments().contains("--test");
 QTemporaryDir temp;
 QString path=test?temp.path():QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation);
 QDir().mkpath(path);
 QLockFile lock(path+"/instance.lock");
 if(!lock.tryLock()){
    QMessageBox::information(nullptr,"Help My Back","Help My Back đang chạy trong khay hệ thống.\nAlready running in the system tray.");
    return 0;
 }
 Host host(path);
 QQmlApplicationEngine engine;
 engine.rootContext()->setContextProperty("host",&host);
 engine.rootContext()->setContextProperty("testing",test);
 engine.rootContext()->setContextProperty("hiddenStart",app.arguments().contains("--tray")&&QSystemTrayIcon::isSystemTrayAvailable());
 engine.load(QUrl("qrc:/ui/Main.qml"));
 if(engine.rootObjects().isEmpty())return 2;
 auto w=qobject_cast<QQuickWindow*>(engine.rootObjects().first());
 if(test && app.arguments().contains("--idle")){
    w->hide();
    host.start(w);
    QTimer::singleShot(12000,&app,&QApplication::quit);
 }else if(test){
    QTimer::singleShot(1200,w,[w]{w->grabWindow().save("dashboard.png"); QMetaObject::invokeMethod(w,"check");});
    QTimer::singleShot(2100,w,[w]{
       w->grabWindow().save("dark.png");
       if(auto rest=w->findChild<QQuickWindow*>("rest"))rest->grabWindow().save("break.png");
       w->setProperty("page",3);
    });
    QTimer::singleShot(3000,w,[w]{w->grabWindow().save("studio.png");w->setProperty("page",5);});
    QTimer::singleShot(3800,w,[w]{w->grabWindow().save("settings.png");});
    QTimer::singleShot(4500,&app,[&]{app.exit(w->property("passed").toBool()?0:3);});
 }else host.start(w);
 return app.exec();
}
#include "main.moc"


