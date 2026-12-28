"""Korean text.  {X} is one of the game's own 16x16 kanji pictures (two columns wide).

Messages: a window of 22 columns x 3 lines (the code allows 4, but the 4th falls outside the window).  Ending pages: 32 columns x 4 lines, centred.
我王 is written 아왕 (the Korean reading of the characters; the user's choice).  Message 32 names 邪鬼 although the game gives the
充 item for another boss; the original text does the same, so it is kept.
"""

GATE = "아왕이여, {%s}의 문을 지나려면\n{%s}{鬼}를 쓰러뜨리고 {%s}의 영목을\n손에 넣어야 합니다."

MESSAGES = {
    0: GATE % ("天", "凶", "天"),
    1: "아왕이여, {斬}의 영목을 가졌다면\n이 늪을 넘은 곳에서 왼쪽으로\n돌아 들어가세요.",
    2: "아왕이여, 문을 지나려면\n문의 이름과 같은 영목이\n필요합니다. 자, 가세요.",
    3: "아왕이여, {斬}의 영목을 가졌다면\n이 앞의 늪에서 왼쪽으로\n돌아 들어가세요.",
    8: GATE % ("空", "邪", "空"),
    9: "아왕이여, {凶}의 영목을 가졌다면\n이 앞에서 오른쪽으로 꺾으세요.\n{鬼}의 문이 있을 것입니다.",
    16: GATE % ("水", "狂", "水"),
    24: GATE % ("明", "武", "明"),
    32: GATE % ("充", "邪", "充"),
    33: "아왕이여, {武}의 세계부터는\n{転}과 {生}을 잘 써야만\n나아갈 수 있습니다. 자, 가세요.",
    40: "아왕이여, {怒}{鬼}와 싸우려면\n마음의 구슬 다섯 개가\n필요합니다. 자, 가세요.",
}

# ending pages: 0-2 are shown in order, 3 is the message behind the hidden key
ENDING = [
    "아왕이여, 마침내 당신은\n올바른 마음을 지닌 인간으로\n다시 태어날 수 있게 되었습니다.\n당신 자신과의 싸움에서 이긴 것입니다.",
    "그러나 이것으로 안심해서는 안 됩니다.\n악령들은 언제나\n인간의 마음속에 들어가려고\n틈을 엿보고 있습니다.",
    "아왕이여, 자, 가세요.\n새로운 당신의 길을,\n이 세상에 사랑이 있는 한.",
    "축하합니다.\n수고하셨습니다.\n아케미가 보내는 사랑의 말은,\nFULLITEMDAYOON 이에요",
]
