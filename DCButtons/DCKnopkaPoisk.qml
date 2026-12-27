import QtQuick //2.15
import QtQuick.Layouts//Размеры слота в Row/ColumnLayout.
//import QtQuick.Handlers//Не требуется в Qt 6.2+

Item {
    id: root
    //Свойства.
	property int ntWidth: 2
	property int ntCoff: 8
	property color clrKnopki: "grey"
	//Цвет внутреннего круга линзы: прозрачный, просвечивает фон кнопки - иначе
	//лупа на тёмном фоне выглядит просто жёлтым кругом (issue #391).
	property color clrFona: "transparent"
    property real minDarker: 0.7//Миннимальная затемнённость кнопки, когда она не активная.
    property real maxDarker: 1.3//Максимальная затемнённость кнопки, когда она нажата.
    property bool enabled: true//true - активирована, false - деактивированна кнопка.
    property bool pressed: tphKnopkaPoisk.pressed//true - нажали false - не нажали
    //property bool pressed: maKnopkaPoisk.pressed//true - нажали false - не нажали
    property real tapHeight: ntWidth*ntCoff//Высота зоны нажатия пальцем или мышкой
    property real tapWidth: ntWidth*ntCoff//Ширина зоны нажатия пальцем или мышкой
    //Настройки.
    height: tapHeight
    width: tapWidth
    opacity: 1
    //Без этого layout даёт нулевой слот и иконка наезжает на соседей.
    Layout.preferredWidth: tapWidth
    Layout.preferredHeight: tapHeight
    //Сигналы.
	signal clicked();
    //Функции.
    //Для Авроры комментируем TapHandler, расскомментируем MouseArea и наоборот.
    TapHandler {//Обработка нажатия, замена MouseArea с Qt5.10
        id: tphKnopkaPoisk
		enabled: root.enabled
        onTapped: {
            if(root.enabled)//Если активирована кнопка, то...
                root.clicked();//Обрабатываем клик.
        }
    }
    /*
    MouseArea {
        id: maKnopkaPoisk
        anchors.fill: root
		enabled: root.enabled
        onClicked: {
            if(root.enabled)//Если активирована кнопка, то...
                root.clicked();//Обрабатываем клик.
        }
    }
    */
    Item {
        id: tmKnopkaPoisk
        height: root.ntWidth*root.ntCoff
        width: height
        anchors.centerIn: root

		//Большой круг линзы: КОЛЬЦО - серединка прозрачная, фон страницы просвечивает
		//сквозь стекло, и силуэт читается как лупа на любом фоне (issue #391).
		Rectangle {
            id: rctKrugBolshoi
            z: 1
            width: tmKnopkaPoisk.width/4*3
            height: width
            anchors.top: tmKnopkaPoisk.top
            anchors.left: tmKnopkaPoisk.left

            color: "transparent"//Серединка линзы не закрашивается никогда
            border.width: Math.max(2, Math.round(width/6))//Толщина ободка линзы
            border.color: {
                if(root.enabled)//Если активирована кнопка, то...
                    tphKnopkaPoisk.pressed ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                    //maKnopkaPoisk.containsMouse ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                else//Если деактивирована кнопка, то...
                    Qt.darker(clrKnopki, root.minDarker)
            }
            radius: width/2
        }
		Rectangle {
            id: rctKrugMali
            z: 4
            width: tmKnopkaPoisk.width/2
            height: width
            anchors.centerIn: rctKrugBolshoi

            color: {
                if(root.enabled)
                    clrFona
                else
                    Qt.darker(clrFona, root.minDarker)
            }
			radius: width/2
        }
		Rectangle {
            id: rctRuchkaOdin
            z: 2
            width: tmKnopkaPoisk.width/4
            height: width
            anchors.top: rctKrugMali.bottom
            anchors.left: rctKrugMali.right

            color: {
                if(root.enabled)//Если активирована кнопка, то...
                    tphKnopkaPoisk.pressed ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                    //maKnopkaPoisk.containsMouse ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                else//Если деактивирована кнопка, то...
                    Qt.darker(clrKnopki, root.minDarker)
            }
            radius: width/2
		}
		Rectangle {
            id: rctRuchkaDva
            z: 3
            width: tmKnopkaPoisk.width/4
            height: width
            anchors.verticalCenter: rctRuchkaOdin.top
            anchors.horizontalCenter: rctRuchkaOdin.left

            color: {
                if(root.enabled)//Если активирована кнопка, то...
                    tphKnopkaPoisk.pressed ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                    //maKnopkaPoisk.containsMouse ? Qt.darker(clrKnopki, root.maxDarker) : clrKnopki
                else//Если деактивирована кнопка, то...
                    Qt.darker(clrKnopki, root.minDarker)
            }
            radius: width/2
        } 
    } 
}
