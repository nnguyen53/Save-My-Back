import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Effects
import QtMultimedia

ApplicationWindow {
 id: root
 title: "Help My Back"
 width: testing?1130:Math.min(1130,Screen.desktopAvailableWidth)
 height: testing?750:Math.min(750,Screen.desktopAvailableHeight)
 minimumWidth: 800
 minimumHeight: 550
 visible: !hiddenStart
 property var cfg: Object.assign({
   en:false,dark:false,minutes:30,rest:120,mode:0,volume:55,songs:[],song:"",
   pictures:[],picture:"",random:false,dim:15,blur:0,fit:0,
   message:"",face:"Segoe UI",ink:"#233417",size:27,xPos:50,y:32,
   clockFace:"Segoe UI",clockColor:"#233417",clockSize:92,clockX:50,cy:52,
   mini:false,scale:100,mx:50,my:60
 },JSON.parse(host.load()))
 function set(k,v){
   let o=Object.assign({},cfg)
   o[k]=v
   cfg=o
   host.save(JSON.stringify(o))
 }
 function tr2(v,e){return cfg.en?e:v}
 property bool night: cfg.dark
 property color fg: night?"#f1f6ef":"#203418"
 property color muted: night?"#abbab1":"#617055"
 property color card: night?"#192621":"#ffffff"
 property color soft: night?"#293c32":"#e9efde"
 property color accent: night?"#c4fc60":"#63863b"
 property color activeText: night?"#172212":"white"
 color: night?"#0b1511":"#f0efe9"
 font.family:"Segoe UI"
 palette.windowText:fg
 palette.text:fg
 palette.buttonText:fg
 palette.base:soft
 palette.button:soft
 palette.window:card
 palette.highlight:accent
 palette.highlightedText:activeText
 property int page:0
 property var pages:cfg.en?["Overview","Statistics","Sounds","Break screen","Widget","Settings"]:["Tổng quan","Thống kê","Âm thanh","Màn hình nghỉ","Widget","Cài đặt"]
 property var modes:cfg.en?["Notification","Centered window","Full screen","Sound only"]:["Thông báo nhỏ","Cửa sổ giữa màn hình","Toàn màn hình","Chỉ âm thanh"]
 property int left: 1800
 property bool paused:false
 property int restLeft:0
 property bool preview:false
 property string scene:""
 property var counts:host.week(0)
 property int today:(new Date().getDay()+6)%7
 property string prompt:cfg.message||tr2("Đứng lên và đi lại một chút nhé!","Time to stand up and take a walk!")
 property string bell:"qrc:/chime.wav"
 property string soundName:cfg.song?host.name(cfg.song):tr2("Chuông gió","Wind chime")
 function clock(n){return String(Math.floor(n/60)).padStart(2,"0")+":"+String(n%60).padStart(2,"0")}
 function labels(){host.labels(cfg.en,paused)}
 onPausedChanged:labels()
 Component.onCompleted:{reset();labels()}
 onClosing:function(ev){ev.accepted=false;hide()}
 onVisibilityChanged:if(root.visibility===Window.Minimized)hide()
 function reset(){left=cfg.minutes*60;paused=false}
 function ring(){
   player.stop()
   player.source=cfg.song||bell
   player.play()
   stopAudio.restart()
 }
 MediaPlayer {
   id:player
   audioOutput:AudioOutput {volume:cfg.volume/100}
   onErrorOccurred:if(source.toString()!==root.bell){source=root.bell;play();warning.open()}
 }
 Timer{id:stopAudio;interval:15000;onTriggered:player.stop()}
 Popup{id:warning;anchors.centerIn:parent;contentItem:Label{text:root.tr2("Không đọc được tệp. Đã dùng chuông mặc định.","File unavailable. Using default chime.")} onOpened:warningTimer.start()}
 Timer{id:warningTimer;interval:3500;onTriggered:warning.close()}
 function showRest(full,test){
   preview=test
   scene=cfg.random&&cfg.pictures.length?cfg.pictures[Math.floor(Math.random()*cfg.pictures.length)]:cfg.picture
   restLeft=cfg.rest
   if(full)rest.showFullScreen()
   else{
     rest.showNormal()
     rest.width=Math.min(800,Screen.desktopAvailableWidth)
     rest.height=Math.min(500,Screen.desktopAvailableHeight)
     rest.x=root.screen.virtualX+(root.screen.width-rest.width)/2
     rest.y=root.screen.virtualY+(root.screen.height-rest.height)/2
   }
   rest.raise()
 }
 function endRest(delay){
   rest.hide()
   restLeft=0
   player.stop()
   if(!preview)left=delay?300:cfg.minutes*60
   preview=false
 }
 function remind(mode,test){
   if(!test){host.record();counts=host.week(0);left=cfg.minutes*60}
   ring()
   if(mode===0)host.notify(prompt)
   if(mode===1||mode===2)showRest(mode===2,test)
 }
 function step(n){
   let day=(new Date().getDay()+6)%7
   if(day!==today){today=day;counts=host.week(0)}
   if(restLeft>0){restLeft=Math.max(0,restLeft-n);if(!restLeft)endRest(false)}
   else if(!paused){
     left-=n
     if(left<=0)remind(host.full()?3:cfg.mode,false)
   }
 }
 Connections {
   target:host
   function onTick(seconds){root.step(seconds)}
   function onBring(){root.showNormal();root.raise();root.requestActivate()}
   function onToggle(){root.paused=!root.paused}
   function onSuspended(){player.stop()}
 }
 component Txt: Text {
   font.family:"Segoe UI";font.pixelSize:16;color:root.fg
   elide:Text.ElideRight;verticalAlignment:Text.AlignVCenter
 }
 component Btn: Button {
   id:b
   property bool primary:false
   property bool selected:false
   padding:14;verticalPadding:10
   implicitHeight:42
   contentItem:Txt{text:b.text;font.weight:Font.DemiBold;font.pixelSize:15;horizontalAlignment:Text.AlignHCenter;color:b.primary?root.activeText:root.fg}
   background:Rectangle{radius:18;color:b.primary?root.accent:b.selected||b.hovered?root.soft:"transparent";border.width:b.activeFocus?2:0;border.color:root.accent}
   opacity:down?.7:enabled?1:.5
   HoverHandler{cursorShape:Qt.PointingHandCursor}
 }
 component Panel:Rectangle{radius:24;color:root.card;clip:true}
 component Volume:RowLayout{
   Btn{text:player.playbackState===MediaPlayer.PlayingState?"Ⅱ":"▶";primary:true;onClicked:player.playbackState===MediaPlayer.PlayingState?player.stop():root.ring()}
   Slider{Layout.fillWidth:true;from:0;to:100;value:root.cfg.volume;onMoved:root.set("volume",Math.round(value))}
   Txt{text:root.cfg.volume+"%";font.pixelSize:14}
 }
 component Chart:Panel{
   property int offset:0
   property var values:offset?host.week(offset):root.counts
   ColumnLayout{
     anchors.fill:parent;anchors.margins:20
     RowLayout{
       Txt{text:parent.parent.parent.offset?root.tr2("Tuần trước","Last week"):root.tr2("Tuần này","This week");font.pixelSize:20;font.bold:true;Layout.fillWidth:true}
       Txt{text:root.tr2("Tổng cộng  ","Total  ")+values.reduce((a,b)=>a+b,0);color:root.muted}
     }
     Item{
       Layout.fillHeight:true;Layout.fillWidth:true
       Repeater{
         model:7
         ColumnLayout{
           width:parent.width/7;height:parent.height;x:index*width
           Txt{Layout.alignment:Qt.AlignHCenter;text:values[index];font.pixelSize:13}
           Rectangle{
             Layout.fillHeight:true;Layout.alignment:Qt.AlignHCenter;implicitWidth:Math.min(72,parent.width*.65);radius:8;color:root.soft
             Rectangle{anchors.bottom:parent.bottom;width:parent.width;radius:8;color:root.accent;height:parent.height*values[index]/Math.max(1,...values)}
           }
           Txt{Layout.alignment:Qt.AlignHCenter;font.pixelSize:13;text:(root.cfg.en?["Mo","Tu","We","Th","Fr","Sa","Su"]:["T2","T3","T4","T5","T6","T7","CN"])[index]}
         }
       }
     }
   }
 }
 RowLayout{
   anchors.fill:parent;spacing:0
   Rectangle{
     Layout.preferredWidth:root.width>960?210:176;Layout.fillHeight:true;color:root.card
     ColumnLayout{
       anchors.fill:parent;anchors.margins:12;spacing:9
       RowLayout{
         Layout.topMargin:12;Layout.bottomMargin:32
         Image{source:"qrc:/icon.ico";sourceSize.width:34;sourceSize.height:34}
         Txt{text:"Help My Back";font.bold:true;font.pixelSize:root.width>960?20:16}
       }
       Repeater{
         model:root.pages
         Btn{
           Layout.fillWidth:true;implicitHeight:48;selected:root.page===index
           contentItem:RowLayout{
             Txt{font.family:"Segoe MDL2 Assets";text:["\ue80f","\ue9d2","\ue8d6","\ue7f4","\ue8a7","\ue713"][index];font.pixelSize:19}
             Txt{text:modelData;Layout.fillWidth:true;font.pixelSize:15;font.bold:root.page===index}
           }
           onClicked:root.page=index
         }
       }
       Item{Layout.fillHeight:true}
       Btn{Layout.fillWidth:true;selected:true;text:root.night?root.tr2("☀   Giao diện sáng","☀   Light mode"):root.tr2("☾   Giao diện tối","☾   Dark mode");onClicked:root.set("dark",!root.night)}
     }
   }
   ColumnLayout{
     Layout.fillWidth:true;Layout.fillHeight:true;Layout.margins:root.width>960?24:14;spacing:14
     RowLayout{
       Txt{text:root.page?root.pages[root.page]:root.tr2("Hôm nay","Today");font.pixelSize:30;font.bold:true;Layout.fillWidth:true}
       Txt{text:root.counts[root.today]+root.tr2(" lần nhắc hôm nay",root.counts[root.today]===1?" reminder today":" reminders today");color:root.muted}
       Btn{selected:true;text:root.cfg.en?"EN":"VI";onClicked:{root.set("en",!root.cfg.en);root.labels()}}
     }
     StackLayout{
       currentIndex:root.page;Layout.fillWidth:true;Layout.fillHeight:true
       ColumnLayout{
         spacing:14
         RowLayout{
           Layout.fillHeight:true;Layout.fillWidth:true;spacing:14
           Panel{
             Layout.fillHeight:true;Layout.fillWidth:true;Layout.preferredWidth:460
             Image{anchors.fill:parent;visible:root.night;source:visible?"qrc:/night.png":"";fillMode:Image.PreserveAspectCrop;opacity:.56}
             Item{
               anchors.centerIn:parent;width:Math.min(parent.width,parent.height)-16;height:width
               Repeater{
                 model:72
                 Item{
                   anchors.fill:parent;rotation:index*5
                   Rectangle{anchors.horizontalCenter:parent.horizontalCenter;width:parent.width*.014;height:parent.width*.063;radius:4;color:index<72*root.left/(root.cfg.minutes*60)?root.accent:root.soft}
                 }
               }
               Column{
                 anchors.centerIn:parent;spacing:parent.width*.022
                 Txt{anchors.horizontalCenter:parent.horizontalCenter;text:root.tr2("Lần nghỉ tiếp theo","Next break");font.pixelSize:Math.max(14,parent.parent.width*.05)}
                 Txt{anchors.horizontalCenter:parent.horizontalCenter;text:root.clock(root.left);font.bold:true;color:root.night?root.accent:root.fg;font.pixelSize:parent.parent.width*.19}
                 Row{
                   anchors.horizontalCenter:parent.horizontalCenter;spacing:5
                   Btn{primary:true;text:root.paused?root.tr2("▶  Tiếp tục","▶  Resume"):root.tr2("Ⅱ  Tạm dừng","Ⅱ  Pause");onClicked:root.paused=!root.paused}
                   Btn{selected:true;text:"↻";implicitWidth:44;onClicked:root.reset()}
                 }
               }
             }
           }
           ColumnLayout{
             Layout.fillWidth:true;Layout.preferredWidth:345;spacing:14
             Panel{
               Layout.fillWidth:true;Layout.fillHeight:true
               Image{anchors.fill:parent;source:root.cfg.picture && !/\.mp4$/i.test(root.cfg.picture)?root.cfg.picture:"qrc:/zen.png";fillMode:Image.PreserveAspectCrop;onStatusChanged:if(status===Image.Error)source="qrc:/zen.png"}
               Btn{anchors.left:parent.left;anchors.bottom:parent.bottom;anchors.margins:14;text:root.pages[3]+"   ↗";selected:true;onClicked:root.page=3}
             }
             Panel{
               Layout.fillWidth:true;Layout.preferredHeight:140
               ColumnLayout{
                 anchors.fill:parent;anchors.margins:14
                 Btn{Layout.fillWidth:true;text:"♫   "+root.soundName+"   ›";onClicked:root.page=2}
                 Volume{Layout.fillWidth:true}
               }
             }
           }
         }
         Chart{Layout.fillWidth:true;Layout.preferredHeight:Math.max(148,root.height*.26)}
       }
       ColumnLayout{
         Chart{Layout.fillHeight:true;Layout.fillWidth:true}
         Chart{offset:1;Layout.fillHeight:true;Layout.fillWidth:true}
       }
       Panel{
         ColumnLayout{
           anchors.fill:parent;anchors.margins:24;spacing:16
           Txt{text:root.soundName;font.pixelSize:24;font.bold:true;Layout.fillWidth:true}
           Volume{Layout.fillWidth:true}
           Btn{text:root.tr2("+  Thêm âm thanh","+  Add sounds");primary:true;onClicked:root.addFiles(true)}
           ListView{
             Layout.fillHeight:true;Layout.fillWidth:true;clip:true
             model:[""].concat(root.cfg.songs)
             delegate:Btn{width:ListView.view.width;selected:root.cfg.song===modelData;text:modelData?host.name(modelData):root.tr2("Chuông gió","Wind chime");onClicked:{root.set("song",modelData);root.ring()}}
           }
           Btn{visible:!!root.cfg.song;text:root.tr2("Bỏ khỏi thư viện","Remove from library");onClicked:{player.stop();root.set("songs",root.cfg.songs.filter(s=>s!==root.cfg.song));root.set("song","")}}
         }
       }
       Panel{
         ScrollView{
           id:scroll
           anchors.fill:parent;anchors.margins:20;clip:true;contentWidth:availableWidth
           ColumnLayout{
             width:scroll.availableWidth-16;spacing:14
             RowLayout{
               Btn{text:root.tr2("+  Ảnh / GIF / MP4","+  Photo / GIF / MP4");selected:true;onClicked:root.addFiles(false)}
               Btn{text:root.tr2("Xem trước","Preview");primary:true;onClicked:root.showRest(false,true)}
               Btn{text:root.tr2("Toàn màn hình","Full screen");selected:true;onClicked:root.showRest(true,true)}
             }
             RowLayout{
               ComboBox{
                 Layout.fillWidth:true;model:["Zen Landscape"].concat(root.cfg.pictures.map(s=>host.name(s)))
                 currentIndex:1+root.cfg.pictures.indexOf(root.cfg.picture)
                 onActivated:root.set("picture",index?root.cfg.pictures[index-1]:"")
               }
               Btn{text:"−";enabled:!!root.cfg.picture;onClicked:{root.set("pictures",root.cfg.pictures.filter(s=>s!==root.cfg.picture));root.set("picture","")}}
               CheckBox{text:root.tr2("Ngẫu nhiên","Shuffle");checked:root.cfg.random;onClicked:root.set("random",checked)}
             }
             RowLayout{
               Txt{text:root.tr2("Hiển thị","Fit")}
               ComboBox{model:root.cfg.en?["Cover","Contain","Stretch"]:["Phủ kín","Vừa khung","Kéo giãn"];currentIndex:root.cfg.fit;onActivated:root.set("fit",index)}
               Txt{text:root.tr2("Nghỉ (giây)","Rest (sec)")}
               NumberBox{field:"rest";from:5;to:3600}
             }
             Adjust{titleText:root.tr2("Làm tối","Dim");field:"dim"}
             Adjust{titleText:root.tr2("Làm nhòe","Blur");field:"blur"}
             Txt{text:root.tr2("Lời nhắc","Reminder");font.bold:true}
             TextField{Layout.fillWidth:true;text:root.cfg.message;placeholderText:root.tr2("Đứng lên và đi lại một chút nhé!","Time to stand up and take a walk!");maximumLength:120;onTextEdited:root.set("message",text)}
             Typography{}
             Txt{text:root.tr2("Đồng hồ","Timer");font.bold:true}
             Typography{timerStyle:true}
           }
         }
       }
       Panel{
         ColumnLayout{
           anchors.fill:parent;anchors.margins:28;spacing:24
           CheckBox{text:root.tr2("Hiển thị đồng hồ nổi","Show floating timer");checked:root.cfg.mini;onClicked:root.set("mini",checked)}
           Adjust{field:"scale";titleText:root.tr2("Kích thước","Size");low:80;high:180}
           Txt{text:root.tr2("Kéo phần số để di chuyển đồng hồ.","Drag the digits to move the widget.")}
           Btn{selected:true;text:root.tr2("Đưa về góc trái","Return to top left");onClicked:{mini.x=50;mini.y=60;root.set("mx",50);root.set("my",60)}}
           Item{Layout.fillHeight:true}
         }
       }
       Panel{
         ColumnLayout{
           anchors.fill:parent;anchors.margins:24;spacing:12
           RowLayout{
             Txt{text:root.tr2("Chu kỳ (phút)","Interval (minutes)");Layout.fillWidth:true}
             NumberBox{field:"minutes";from:1;to:240}
           }
           RowLayout{
             Txt{text:root.tr2("Kiểu nhắc nghỉ","Reminder mode");Layout.fillWidth:true}
             ComboBox{model:root.modes;currentIndex:root.cfg.mode;implicitWidth:220;onActivated:root.set("mode",index)}
             Btn{text:root.tr2("Thử","Test");selected:true;onClicked:root.remind(root.cfg.mode,true)}
           }
           Txt{Layout.fillWidth:true;wrapMode:Text.WordWrap;color:root.muted;text:root.tr2("Khi ứng dụng khác chiếm toàn màn hình, chỉ phát âm thanh.","Only play sound when another app is full screen.")}
           CheckBox{text:root.tr2("Khởi động cùng Windows","Start with Windows");checked:host.autorun(-1);onClicked:checked=host.autorun(checked?1:0)}
           CheckBox{text:root.tr2("Giao diện tối","Dark mode");checked:root.night;onClicked:root.set("dark",checked)}
           ComboBox{model:["Tiếng Việt","English"];currentIndex:root.cfg.en?1:0;onActivated:{root.set("en",index===1);root.labels()}}
           Item{Layout.fillHeight:true}
           Btn{text:root.tr2("Thoát Help My Back","Quit Help My Back");selected:true;onClicked:Qt.quit()}
         }
       }
     }
   }
 }
 function addFiles(sound){
   let files=host.selectFiles(sound)
   if(!files.length)return
   let k=sound?"songs":"pictures"
   set(k,Array.from(new Set(cfg[k].concat(files))))
   set(sound?"song":"picture",files[0])
   if(sound)player.stop()
 }
 component NumberBox:SpinBox{
   required property string field
   editable:true;value:root.cfg[field]
   onValueModified:{root.set(field,value);if(field==="minutes")root.reset()}
 }
 component Adjust:RowLayout{
   required property string field
   required property string titleText
   property int low:0
   property int high:100
   Layout.fillWidth:true
   Txt{text:parent.titleText;Layout.preferredWidth:150}
   Slider{Layout.fillWidth:true;from:parent.low;to:parent.high;value:root.cfg[parent.field];onMoved:root.set(parent.field,Math.round(value))}
   Txt{text:root.cfg[parent.field]+"%";Layout.preferredWidth:52}
 }
 property var families:host.fonts()
 component Typography:ColumnLayout{
   id:typ
   property bool timerStyle:false
   property string fontKey:timerStyle?"clockFace":"face"
   property string colorKey:timerStyle?"clockColor":"ink"
   Layout.fillWidth:true
   RowLayout{
     ComboBox{Layout.fillWidth:true;model:root.families;currentIndex:root.families.indexOf(root.cfg[typ.fontKey]);onActivated:root.set(typ.fontKey,currentText)}
     NumberBox{field:typ.timerStyle?"clockSize":"size";from:12;to:typ.timerStyle?160:56}
     Btn{text:root.cfg[typ.colorKey];selected:true;onClicked:root.set(typ.colorKey,host.color(root.cfg[typ.colorKey]))}
   }
   Adjust{field:typ.timerStyle?"clockX":"xPos";titleText:root.tr2("Vị trí ngang","Horizontal position");low:10;high:90}
   Adjust{field:typ.timerStyle?"cy":"y";titleText:root.tr2("Vị trí dọc","Vertical position");low:8;high:80}
 }
 Window{
   id:mini
   transientParent:null
   flags:Qt.FramelessWindowHint|Qt.Tool|Qt.WindowStaysOnTopHint
   visible:root.cfg.mini
   width:200*root.cfg.scale/100;height:60*root.cfg.scale/100
   x:root.cfg.mx;y:root.cfg.my;color:"transparent"
   Rectangle{
     anchors.fill:parent;radius:height/2;color:root.card;border.color:root.accent
     RowLayout{
       anchors.fill:parent;anchors.leftMargin:16;anchors.rightMargin:6;spacing:0
       Txt{
         Layout.fillWidth:true;text:root.clock(root.restLeft||root.left);font.bold:true;font.pixelSize:mini.height*.42
         MouseArea{anchors.fill:parent;onPressed:mini.startSystemMove()}
       }
       Btn{implicitWidth:38;padding:2;text:root.paused?"▶":"Ⅱ";onClicked:root.paused=!root.paused}
       Btn{implicitWidth:30;padding:2;text:"×";onClicked:root.set("mini",false)}
     }
   }
   onXChanged:if(visible)persist.restart()
   onYChanged:if(visible)persist.restart()
   Timer{id:persist;interval:500;onTriggered:{root.set("mx",mini.x);root.set("my",mini.y)}}
 }
 Window{
   id:rest;objectName:"rest"
   transientParent:null
   title:"Help My Back"
   flags:Qt.Window|Qt.WindowStaysOnTopHint
   width:800;height:500;color:"#192719"
   onClosing:function(e){e.accepted=false;root.endRest(false)}
   Shortcut{sequence:"Escape";enabled:rest.visible;onActivated:root.endRest(false)}
   Loader{
     anchors.fill:parent;active:rest.visible
     sourceComponent:Item{
       property int fitMode:[Image.PreserveAspectCrop,Image.PreserveAspectFit,Image.Stretch][root.cfg.fit]
       property bool movie:/\.mp4$/i.test(root.scene)
       property bool gif:/\.gif$/i.test(root.scene)
       Item{
         anchors.fill:parent;clip:true
         layer.enabled:root.cfg.blur>0
         layer.effect:MultiEffect{blurEnabled:true;blur:root.cfg.blur/100}
         Image{anchors.fill:parent;fillMode:fitMode;source:movie||gif||!root.scene?"qrc:/zen.png":root.scene;onStatusChanged:if(status===Image.Error)source="qrc:/zen.png"}
         AnimatedImage{anchors.fill:parent;fillMode:fitMode;source:gif?root.scene:"";cache:false}
         VideoOutput{id:video;anchors.fill:parent;fillMode:fitMode}
         MediaPlayer{source:movie?root.scene:"";videoOutput:video;autoPlay:movie;loops:MediaPlayer.Infinite}
       }
       Rectangle{anchors.fill:parent;color:"black";opacity:root.cfg.dim/100}
       Text{
         width:Math.min(implicitWidth,parent.width*.94);horizontalAlignment:Text.AlignHCenter
         x:Math.max(0,Math.min(parent.width-width,parent.width*root.cfg.xPos/100-width/2))
         text:root.prompt;font.family:root.cfg.face;font.pixelSize:root.cfg.size;font.bold:true;color:root.cfg.ink
         y:parent.height*root.cfg.y/100-height/2;wrapMode:Text.WordWrap
       }
       Text{
         x:Math.max(0,Math.min(parent.width-width,parent.width*root.cfg.clockX/100-width/2));text:root.clock(root.restLeft)
         font.family:root.cfg.clockFace;font.pixelSize:root.cfg.clockSize;font.bold:true;color:root.cfg.clockColor
         y:parent.height*root.cfg.cy/100-height/2
       }
       Row{
         anchors.bottom:parent.bottom;anchors.bottomMargin:26;anchors.horizontalCenter:parent.horizontalCenter;spacing:14
         Btn{primary:true;text:root.preview?root.tr2("Đóng","Close"):root.tr2("Đã đứng dậy","I stood up");onClicked:root.endRest(false)}
         Btn{visible:!root.preview;selected:true;text:root.tr2("Nhắc sau 5 phút","Snooze 5 min");onClicked:root.endRest(true)}
       }
     }
   }
 }
 property bool passed:false
 function check(){
   if(!testing)return
   paused=true;step(30);if(left!==1800)return
   reset();set("mode",3);set("volume",0);step(1800)
   if(counts[today]!==1||left!==1800)return
   showRest(false,false);step(1);if(restLeft!==119)return
   endRest(true);if(left!==300)return
   set("dark",true);set("en",true);set("mini",true)
   passed=true
   showRest(false,true)
 }
}



