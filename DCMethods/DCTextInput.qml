import QtQuick //2.15
//DCTextInput - ШАБЛОН ДЛЯ РАБОТЫ СО СТРОКОЙ ТЕКСТА. (33 БУКВЫ, работает ESCAPE и ENTER)
Item {
    id: root
    //Свойства.
    property alias text: txnTextInput.text //Текст
	property alias textInput: txnTextInput//Передаём в виде свойства весь объект TextInput
    property alias radius: rctTextInput.radius//Радиус рабочей зоны
    property color clrFona: "transparent"//Цвет фона.
    property alias clrTexta: txnTextInput.color //цвет текста
    property alias bold: txnTextInput.font.bold
    property alias italic: txnTextInput.font.italic
		property bool mobileFocus: false//Мобильный автозахват фокуса при явном вызове ввода.
property bool blSqlProtect: false//true - защита от Sql инъекция, прещён ввод определённых символов
		property bool isNumber: false//true - ввод одних цифр
		property bool isUpper: false//true - все заглавные буквы
    property int  ntWidth: 2
    property int ntCoff: 8
    property alias placeholderText: txtTextInput.text//Текст в строке, подсказывающий, что нужно вводить юзеру
    property alias placeholderColor: txtTextInput.color//Цвет текста подсказки
    //Максимальная длина ввода текста (по умолчанию 33, как было зашито).
    property int maximumLength: 33
    //Настройки.
    anchors.fill: parent
    //Сигналы.
	signal clickedEnter();//Сигнал нажатия Enter
	signal clickedEscape();//Сигнал нажатия Escape
    signal clickedCopyToClipboard();//Скопировать в буфер обмена.
    signal sgnDebug(string strDebug);//Сигнал, излучающий ошибку из виджета.
    //Функции.
	function ustText (strText){//Функция вставления текста, нужна для Android и обновления вирт клавиатуры.
        var blBylFokus = txnTextInput.activeFocus//Запоминаем, был ли фокус активен (issue #373).
        txnTextInput.focus = false//Убрать фокус.
        txnTextInput.text = strText//Вставить текст.
        Qt.callLater(function() {//Пауза в такт.
            if (!rctTextInput || !txnTextInput) return;//Объект уничтожен (страница закрыта).
            //Фокус возвращаем только если он был: иначе заполнение формы значениями
            //само тянет активный фокус на последнее поле и на мобильном раскрывает
            //вирт клавиатуру поверх страницы (issue #373).
            if (blBylFokus)
                txnTextInput.focus = true//Установить фокус.
            Qt.inputMethod.reset();//Сбросить виртуальную клавиатуру, чтоб при удалении обновлялся текст.
        })
	}
	// Issue #444: onTextChanged/onWidthChanged экземпляра (привязка текста к
	// полям бэкенда в формах Предприятие/Контрагенты) перезаписывает
	// однотипные обработчики root и автомасштаб молча отключался. Connections
	// внутреннему TextInput экземпляром не перезаписывается - масштабирование
	// живёт здесь при любом обработчике текста на экземпляре.
	Connections {
		target: txnTextInput
		//callLater - чтоб успела пересчитаться ширина вставленного текста.
		function onTextChanged() { Qt.callLater(fnAvtoMasshtab) }
		function onWidthChanged() { Qt.callLater(fnAvtoMasshtab) }
	}
	Connections {
		target: rctTextInput
		//Смена высоты поля (зум шрифта) меняет базовый размер шрифта значения.
		function onHeightChanged() { Qt.callLater(fnAvtoMasshtab) }
	}
	// Защита от рекурсии: смена pixelSize меняет implicitWidth текста и
	// повторно дёргает onWidthChanged, пока цикл масштабирования не завершён.
	property bool blMasshtabiruem: false
	// Приводит размер шрифта значения к ширине поля: длинное значение
	// уменьшает шрифт, освободившееся место - возвращает к базовому размеру.
	function fnAvtoMasshtab() {
		if (!rctTextInput || !txnTextInput) return//Объект уничтожен (страница закрыта).
		if (blMasshtabiruem) return//Не входить повторно из onWidthChanged.
		if (rctTextInput.height <= 0) return//Защита от нулевого или отрицательного размера.
		blMasshtabiruem = true
		var ntBaza = rctTextInput.height - root.ntCoff//Базовый размер шрифта поля.
		if (!txnTextInput.text) {//Пустое поле возвращаем к базовому размеру.
			txnTextInput.font.pixelSize = ntBaza
			blMasshtabiruem = false
			return
		}
		if (txnTextInput.width > rctTextInput.width) {//Текст длиннее поля: уменьшаем.
			for (let ltShag = txnTextInput.font.pixelSize; ltShag > 0; ltShag--) {
				txnTextInput.font.pixelSize = ltShag
				if (txnTextInput.width <= rctTextInput.width) break
			}
		}
		else if (txnTextInput.font.pixelSize < ntBaza) {//Места хватает: растим к базовому.
			for (var ltShag = txnTextInput.font.pixelSize + 1; ltShag <= ntBaza; ltShag++) {
				txnTextInput.font.pixelSize = ltShag
				if (txnTextInput.width > rctTextInput.width) {
					txnTextInput.font.pixelSize--
					break
				}
			}
		}
		blMasshtabiruem = false
	}
	Rectangle {
        id: rctTextInput
		anchors.fill: root
		//Цвет фона поля.
		color: root.clrFona//Цвет фона.
		clip: true//Обрезаем текст, который выходит за границы этогопрямоугольника.
		visible: {
			if(root.visible){//Если видимый виджет, то...
				txnTextInput.readOnly = false;//Можно редактировать.
				//Автозахват фокуса при видимости только на ПК: при открытии страницы на
				//мобильном вирт клавиатура раскрывается поверх и поле не видно (#373).
				//Но когда ввод явно вызвал пользователь (mobileFocus), фокус берём
				//и на мобильном, с паузой, чтобы клавиатура успела развернуться.
				if (Qt.platform.os !== "android" && Qt.platform.os !== "ios") {
					txnTextInput.focus = true;//Фокусируемся.
					txnTextInput.forceActiveFocus();//Напрямую форсируем фокус, по другому не работает.
				}
				else if (root.mobileFocus) {//Мобильный с явным вызовом ввода...
					Qt.callLater(function() {//Пауза в такт, чтоб отрисовался виджет.
						if (root.visible && !txnTextInput.readOnly)
							txnTextInput.forceActiveFocus();//Форсируем фокус, развернёт клавиатуру.
					});
				}
				return true;//Видимый
			}
			else{//Если невидимый виджет, то...
				txnTextInput.readOnly = true;//Нельзя редактировать.
				txnTextInput.focus = false;//Не фокусируемся.
				return false;//Невидимый
			}
		}
        TextInput {//Область текста.
            id: txnTextInput
            anchors.centerIn: rctTextInput
            //anchors.fill: rctTextInput
            color: "black"//цвет текста
			horizontalAlignment: TextInput.AlignHCenter
			verticalAlignment: TextInput.AlignVCenter

			//TODO Qt6 интерфейс. Закоментировать не нужный.

			validator: RegularExpressionValidator {//Чтоб не было SQL инъекции, запрещены символы ';*%_?\
                //regularExpression: /[0-9a-zA-Zа-яА-ЯёЁ ~`!@#№$^:&<>,./"(){}|=+-]+/
                //Если код начинается с ^ [^.....] то это запретить вводить и перечисляются символы.\\ - это \
				regularExpression: isNumber ? /^[0-9]*$/ :
					blSqlProtect ? /[^';*%_\\?]+/ : /.*/
            }

			//TODO Qt5 Интерфейс. Закоментировать не нужный.
            //validator: RegExpValidator {//Чтоб не было SQL инъекции, запрещены символы ';*%_?\
                //regExp: /[0-9a-zA-Zа-яА-ЯёЁ ~`!@#№$^:&<>,./"(){}|=+-]+/
                //Если код начинается с ^ [^.....] то это запретить вводить и перечисляются символы.\\ - это \
                //regExp: blSqlProtect ? /[^';*%_\\?]+/ : /.*/
            //}
            text: ""
            font.pixelSize: rctTextInput.height-root.ntCoff
			//font.capitalization: Font.AllUppercase//Отображает текст весь с заглавных букв.
            //inputMethodHints: Qt.ImhUppercaseOnly//Буквы в виртуальной клавиатуре заглавные
            //cursorPosition: text.length;//Курсор в конец текста
            inputMethodHints: isNumber ? Qt.ImhDigitsOnly :
            	isUpper ? Qt.ImhUppercaseOnly : Qt.ImhNone
            maximumLength: root.maximumLength//Максимальная длина ввода текста.
			readOnly: true//нельзя редактировать.
            focus: false//Фокус не на TextInput
			selectByMouse: true//пользователь может использовать мышь/палец для выделения текста.
			cursorVisible: true//Курсор сделать видимым
			Keys.onPressed: (event) => {//Это запись для Qt6, для Qt5 нужно удалить event =>
                if(event.modifiers & Qt.ControlModifier){//Если нажат "Ctrl"
                    if(event.key === Qt.Key_C){//Если нажата "C",то...
                        root.clickedCopyToClipboard();//Копируем выделенный текст в буфер обмена.
                        event.accepted = true;//Завершаем обработку эвента.
                    }
                }
                else{
                    if((event.key === 16777220)||(event.key === 16777221)){//Код 16777220 и 16777221 - Enter
                        //Preedit-буфер клавиатуры коммитим в поле до сигнала Enter (#805).
                        if (txnTextInput.preeditText) {
                            var pos = txnTextInput.cursorPosition
                            txnTextInput.insert(pos, pos, txnTextInput.preeditText)
                            Qt.inputMethod.reset()
                        }
                        root.clickedEnter();//Излучаем сигнал о том, что нажат Enter.
                        event.accepted = true;//Enter не использовался в качестве сочетания клавишь с другими клав
                    }
                    if(event.key === Qt.Key_Escape){
                        root.clickedEscape();//Излучаем сигнал о том, что нажат Ecape
                    }
                    if(blSqlProtect&&((event.key===63)||(event.key===39)||(event.key===59)||(event.key===42)
                                      ||(event.key === 37)||(event.key === 95)||(event.key === 92))){
                        root.sgnDebug("Нельза использовать символы % ? ' ; * _ \\ ");//Сигнал ошибки
                    }
                }
                //console.log(event.key);
            }
            Text {//Текст, подсказывающий пользователю, что нужно вводить.
                id: txtTextInput
                anchors.centerIn: txnTextInput//Обязательно по центру, иначе масштабирование не будет работать
                font.pixelSize: rctTextInput.height-root.ntCoff
                text: ""//По умолчанию нет надписи.
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: "#aaa"//Светло серый цвет по умолчанию.
                //На Android экранная клавиатура набирает слово в preedit-буфер
                //и text пуст до коммита: подсказка должна прятаться при наборе.
                //Свойства item.inputMethod в QML не существует (ошибка движка);
                //у TextInput preeditText есть начиная с Qt 6.7 (наша база сборок).
                visible: !txnTextInput.text && !txnTextInput.preeditText
				onVisibleChanged: {//Если изменилась видимость, то...
					if(text){//(Защита от пустого текста) Если не пустой текст, то...
						if(visible){//Если подсказка становится видимой, то...
							if (!rctTextInput || !txtTextInput) return;//Если объект уничтожен, выходим
							if (rctTextInput.height <= 0) return; //от отрицательного или нулевого размера
							if(rctTextInput.width > txtTextInput.width){//Если длина строки > длины текста,то
                                for(var ltShag = txtTextInput.font.pixelSize;
												ltShag < rctTextInput.height-root.ntCoff; ltShag++){
									if(txtTextInput.width < rctTextInput.width){//длина текста < динны строки
										txtTextInput.font.pixelSize = ltShag;//Увеличиваем размер шрифта
										if(txtTextInput.width > rctTextInput.width){//Но, если переборщили
											txtTextInput.font.pixelSize--;//То уменьшаем размер шрифта и...
											return;//Выходим из увеличения шрифта.
										}
									}
								}
							}
							else{//Если длина строки меньше длины текста, то...
								for(let ltShag = txtTextInput.font.pixelSize; ltShag > 0; ltShag--){//Цикл --
									if(txtTextInput.width > rctTextInput.width)//Если текст дилиннее строки,то
										txtTextInput.font.pixelSize = ltShag;//Уменьшаем размер шрифта.
									else break;//Для выхода из цикла, как только условие выполнено
								}
							}
						}
					}
				}
            }
        }
    }
	onWidthChanged: {//Если изменилась ширина прямоугольника, то...
		if(txtTextInput.text){//(Защита от пустого текста) Если не пустой текст, то...
			if(txtTextInput.visible){//Если подсказка становится видимой, то...
				if (!rctTextInput || !txtTextInput) return;//Если объект уничтожен, выходим
				if (rctTextInput.height <= 0) return; //от отрицательного или нулевого размера
				if(rctTextInput.width > txtTextInput.width){//Если длина строки > длины текста,то
                    for(var ltShag = txtTextInput.font.pixelSize;
									ltShag < rctTextInput.height-root.ntCoff; ltShag++){
						if(txtTextInput.width < rctTextInput.width){//длина текста < динны строки
							txtTextInput.font.pixelSize = ltShag;//Увеличиваем размер шрифта
							if(txtTextInput.width > rctTextInput.width){//Но, если переборщили
								txtTextInput.font.pixelSize--;//То уменьшаем размер шрифта и...
								return;//Выходим из увеличения шрифта.
							}
						}
					}
				}
				else{//Если длина строки меньше длины текста, то...
					for(let ltShag = txtTextInput.font.pixelSize; ltShag > 0; ltShag--){//Цикл --
						if(txtTextInput.width > rctTextInput.width)//Если текст дилиннее строки,то
							txtTextInput.font.pixelSize = ltShag;//Уменьшаем размер шрифта.
						else break;//Для выхода из цикла, как только условие выполнено
					}
				}
			}
		}
		if(txnTextInput.text){//(Защита от пустого текста) Если не пустой текст, то...
			if(txnTextInput.visible){//Если текст становится видимым, то...
				if (!rctTextInput || !txnTextInput) return;//Если объект уничтожен, выходим
				if (rctTextInput.height <= 0) return; //от отрицательного или нулевого размера
				if(rctTextInput.width > txnTextInput.width){//Если длина строки > длины текста,то
					for(let ltShag = txnTextInput.font.pixelSize;
									ltShag < rctTextInput.height-root.ntCoff; ltShag++){
						if(txnTextInput.width < rctTextInput.width){//длина текста < динны строки
							txnTextInput.font.pixelSize = ltShag;//Увеличиваем размер шрифта
							if(txnTextInput.width > rctTextInput.width){//Но, если переборщили
								txnTextInput.font.pixelSize--;//То уменьшаем размер шрифта и...
								return;//Выходим из увеличения шрифта.
							}
						}
					}
				}
				else{//Если длина строки меньше длины текста, то...
					for(let ltShag = txnTextInput.font.pixelSize; ltShag > 0; ltShag--){//Цикл --
						if(txnTextInput.width > rctTextInput.width)//Если текст дилиннее строки,то
							txnTextInput.font.pixelSize = ltShag;//Уменьшаем размер шрифта.
						else break;//Для выхода из цикла, как только условие выполнено
					}
				}
			}
		}
	}
	onPlaceholderTextChanged: {//Если изменилcя текст подсказки, то...
		if(txtTextInput.text){//(Защита от пустого текста) Если не пустой текст, то...
			if(txtTextInput.visible){//Если подсказка становится видимой, то...
				if (!rctTextInput || !txtTextInput) return;//Если объект уничтожен, выходим
				if (rctTextInput.height <= 0) return; //от отрицательного или нулевого размера
				if(rctTextInput.width > txtTextInput.width){//Если длина строки > длины текста,то
                    for(var ltShag = txtTextInput.font.pixelSize;
									ltShag < rctTextInput.height-root.ntCoff; ltShag++){
						if(txtTextInput.width < rctTextInput.width){//длина текста < динны строки
							txtTextInput.font.pixelSize = ltShag;//Увеличиваем размер шрифта
							if(txtTextInput.width > rctTextInput.width){//Но, если переборщили
								txtTextInput.font.pixelSize--;//То уменьшаем размер шрифта и...
								return;//Выходим из увеличения шрифта.
							}
						}
					}
				}
				else{//Если длина строки меньше длины текста, то...
					for(let ltShag = txtTextInput.font.pixelSize; ltShag > 0; ltShag--){//Цикл --
						if(txtTextInput.width > rctTextInput.width)//Если текст дилиннее строки,то
							txtTextInput.font.pixelSize = ltShag;//Уменьшаем размер шрифта.
						else break;//Для выхода из цикла, как только условие выполнено
					}
				}
			}
		}
	}
	onTextChanged: {//Если изменилcя вводимый текст, то...
        Qt.callLater(function() {//Чтоб успела посчитаться длина строки вставленного текста.
            if (!rctTextInput || !txnTextInput) return;//Объект уничтожен (страница закрыта).
            if(txnTextInput.text){//(Защита от пустого текста) Если не пустой текст, то...
                if(txnTextInput.visible){//Если текст становится видимым, то...
					if (!rctTextInput || !txnTextInput) return;//Если объект уничтожен, выходим
					if (rctTextInput.height <= 0) return; //от отрицательного или нулевого размера
                    if(rctTextInput.width > txnTextInput.width){//Если длина строки > длины текста,то
                        for(var ltShag = txnTextInput.font.pixelSize;
                                        ltShag < rctTextInput.height-root.ntCoff; ltShag++){
                            if(txnTextInput.width < rctTextInput.width){//длина текста < динны строки
                                txnTextInput.font.pixelSize = ltShag;//Увеличиваем размер шрифта
                                if(txnTextInput.width > rctTextInput.width){//Но, если переборщили
                                    txnTextInput.font.pixelSize--;//То уменьшаем размер шрифта и...
                                    return;//Выходим из увеличения шрифта.
                                }
                            }
                        }
                    }
                    else{//Если длина строки меньше длины текста, то...
                        for(let ltShag = txnTextInput.font.pixelSize; ltShag > 0; ltShag--){//Цикл --
                            if(txnTextInput.width > rctTextInput.width)//Если текст дилиннее строки,то
                                txnTextInput.font.pixelSize = ltShag;//Уменьшаем размер шрифта.
							else break;//Для выхода из цикла, как только условие выполнено
                        }
                    }
                }
            }
        })
    }
    TapHandler {//Обрабатывает нажатие только виджета, но не срабаывает на область txnTextInput
        id: tphRoot
        onTapped: {//Если тапнули, то...
            if(root.visible){//Если виджет видимый, то...
                var vrX = point.position.x//Координата клика по X в виджете.
                var vrSeredina = root.width/2//Считаем середину клика
                //Свойство focus уже истинно (выставлено императивно при создании),
                //поэтому повторная запись focus = true - no-op и фокус не переходил.
                //forceActiveFocus передаёт активный фокус надёжно в любом состоянии.
                txnTextInput.forceActiveFocus(Qt.MouseFocusReason);
                if(vrSeredina < vrX)//Если координата клика больше середины, то...
                    txnTextInput.cursorPosition = txnTextInput.text.length;//Курсор в конец текста
                else//Если меньше середины, то...
                    txnTextInput.cursorPosition = 0;//Курсор в начало текста
            }
        }
    }
}
