"""Theme translations (single source, used by gerar-idiomas.py and gerar-pastas.py).

Each key has one text per language, in the order of IDIOMAS. To fix a
translation, change it here and run both generators again.
"""

# code (same as the start of system.language: pt_BR -> pt), native name
IDIOMAS = [
    ('en', 'English'),
    ('fr', 'Français'),
    ('es', 'Español'),
    ('pt', 'Português (Brasil)'),
    ('de', 'Deutsch'),
    ('it', 'Italiano'),
    ('ja', '日本語'),
    ('ko', '한국어'),
    ('zh', '简体中文'),
]
CODIGOS = [c for c, _ in IDIOMAS]
PADRAO = 'en'   # language used when the system one is not in the list

# Theme option names: always follow the system language
MENU = {
    'subset.language': ['Theme language', 'Langue du thème', 'Idioma del tema', 'Idioma do tema',
                        'Sprache des Themes', 'Lingua del tema', 'テーマの言語', '테마 언어', '主题语言'],
    'lang.auto': ['Automatic (system language)', 'Automatique (langue du système)',
                  'Automático (idioma del sistema)', 'Automático (idioma do sistema)',
                  'Automatisch (Systemsprache)', 'Automatica (lingua di sistema)',
                  '自動（システムの言語）', '자동 (시스템 언어)', '自动（系统语言）'],
    'subset.animations': ['Animations', 'Animations', 'Animaciones', 'Animações', 'Animationen',
                          'Animazioni', 'アニメーション', '애니메이션', '动画'],
    'anim.on': ['Animations on', 'Animations activées', 'Animaciones activadas', 'Animações ligadas',
                'Animationen an', 'Animazioni attive', 'アニメーションあり', '애니메이션 켜기', '开启动画'],
    'anim.off': ['Animations off', 'Animations désactivées', 'Animaciones desactivadas',
                 'Animações desligadas', 'Animationen aus', 'Animazioni disattivate',
                 'アニメーションなし', '애니메이션 끄기', '关闭动画'],
    'subset.systemVideoDelay': ['Video delay on games screen', 'Délai de la vidéo (écran des jeux)',
                                'Retraso del vídeo en la pantalla de juegos',
                                'Atraso do vídeo na tela de jogos', 'Videoverzögerung (Spieleliste)',
                                'Ritardo del video (schermata giochi)', 'ゲーム画面の動画の遅延',
                                '게임 화면 동영상 지연', '游戏界面视频延迟'],
    'video.5s': ['5 seconds', '5 secondes', '5 segundos', '5 segundos', '5 Sekunden', '5 secondi',
                 '5秒', '5초', '5秒'],
    'video.2s': ['2 seconds', '2 secondes', '2 segundos', '2 segundos', '2 Sekunden', '2 secondi',
                 '2秒', '2초', '2秒'],
    'video.1s': ['1 second', '1 seconde', '1 segundo', '1 segundo', '1 Sekunde', '1 secondo',
                 '1秒', '1초', '1秒'],
    'video.off': ['Video off', 'Vidéo désactivée', 'Vídeo desactivado', 'Vídeo desligado',
                  'Video aus', 'Video disattivato', '動画なし', '동영상 끄기', '关闭视频'],
    'subset.gameArtwork': ['Game artwork', 'Image du jeu', 'Imagen del juego', 'Imagem do jogo',
                           'Spielbild', 'Immagine del gioco', 'ゲームの画像', '게임 이미지', '游戏图片'],
    'art.box2d': ['2D box', 'Boîte 2D', 'Caja 2D', 'Capa 2D', '2D-Box', 'Box 2D',
                  '2Dパッケージ', '2D 박스', '2D 封面'],
    'art.box3d': ['3D box', 'Boîte 3D', 'Caja 3D', 'Capa 3D', '3D-Box', 'Box 3D',
                  '3Dパッケージ', '3D 박스', '3D 封面'],
    'art.title': ['Title screen', 'Écran titre', 'Pantalla de título', 'Tela de título',
                  'Titelbildschirm', 'Schermata del titolo', 'タイトル画面', '타이틀 화면', '标题画面'],
    'art.image': ['Screenshot', "Capture d'écran", 'Captura de pantalla', 'Captura de tela', 'Screenshot',
                  'Screenshot', 'スクリーンショット', '스크린샷', '截图'],
    'art.logo': ['Game logo', 'Logo du jeu', 'Logo del juego', 'Logo do jogo', 'Spiel-Logo', 'Logo del gioco',
                 'ゲームのロゴ', '게임 로고', '游戏标志'],
    'subset.folderArt': ['Folder image', 'Image du dossier', 'Imagen de la carpeta', 'Imagem da pasta',
                         'Ordnerbild', 'Immagine della cartella', 'フォルダーの画像', '폴더 이미지', '文件夹图片'],
    'folder.controllers': ['Controllers', 'Manettes', 'Mandos', 'Controles', 'Controller', 'Controller',
                           'コントローラー', '컨트롤러', '手柄'],
    'folder.silhouettes': ['Controller silhouettes', 'Silhouettes des manettes', 'Siluetas de mandos',
                           'Silhuetas dos controles', 'Controller-Silhouetten', 'Sagome dei controller',
                           'コントローラーのシルエット', '컨트롤러 실루엣', '手柄剪影'],
    'folder.consoles': ['Consoles', 'Consoles', 'Consolas', 'Consoles', 'Konsolen', 'Console',
                        'ゲーム機本体', '콘솔', '主机'],
    'folder.logo': ['White system logo', 'Logo du système en blanc', 'Logo del sistema en blanco',
                    'Logo branco do sistema', 'Weißes System-Logo', 'Logo del sistema bianco',
                    '白のシステムロゴ', '흰색 시스템 로고', '白色系统标志'],
    'folder.colorlogo': ['Colored system logo', 'Logo du système en couleur', 'Logo del sistema a color',
                         'Logo colorido do sistema', 'Farbiges System-Logo', 'Logo del sistema a colori',
                         'カラーのシステムロゴ', '컬러 시스템 로고', '彩色系统标志'],
    'subset.aspectRatio': ['Theme screen ratio', "Format d'écran du thème",
                           'Proporción de pantalla del tema', 'Proporção da tela do tema',
                           'Bildformat des Themes', 'Proporzioni dello schermo del tema',
                           'テーマの画面比率', '테마 화면 비율', '主题屏幕比例'],
    'subset.infoItem1': ['Info line: item 1', "Ligne d'infos : élément 1",
                         'Línea de información: elemento 1', 'Linha de informações: item 1',
                         'Infozeile: Eintrag 1', 'Riga info: elemento 1', '情報ライン：項目1',
                         '정보 줄: 항목 1', '信息栏：项目1'],
    'subset.infoItem2': ['Info line: item 2', "Ligne d'infos : élément 2",
                         'Línea de información: elemento 2', 'Linha de informações: item 2',
                         'Infozeile: Eintrag 2', 'Riga info: elemento 2', '情報ライン：項目2',
                         '정보 줄: 항목 2', '信息栏：项目2'],
    'subset.infoItem3': ['Info line: item 3', "Ligne d'infos : élément 3",
                         'Línea de información: elemento 3', 'Linha de informações: item 3',
                         'Infozeile: Eintrag 3', 'Riga info: elemento 3', '情報ライン：項目3',
                         '정보 줄: 항목 3', '信息栏：项目3'],
    'info.year': ['Release year', 'Année de sortie', 'Año de lanzamiento', 'Ano de lançamento',
                  'Erscheinungsjahr', 'Anno di uscita', '発売年', '출시 연도', '发行年份'],
    'info.genre': ['Genre', 'Genre', 'Género', 'Gênero', 'Genre', 'Genere', 'ジャンル', '장르', '类型'],
    'info.developer': ['Developer', 'Développeur', 'Desarrollador', 'Desenvolvedora', 'Entwickler',
                       'Sviluppatore', '開発元', '개발사', '开发商'],
    'info.publisher': ['Publisher', 'Éditeur', 'Distribuidor', 'Editora', 'Publisher', 'Editore',
                       '発売元', '배급사', '发行商'],
    'info.players': ['Players', 'Joueurs', 'Jugadores', 'Jogadores', 'Spieler', 'Giocatori',
                     'プレイ人数', '플레이어 수', '玩家人数'],
    'info.rating': ['Rating (stars)', 'Note (étoiles)', 'Valoración (estrellas)', 'Nota (estrelas)',
                    'Bewertung (Sterne)', 'Valutazione (stelle)', '評価（星）', '평점 (별)', '评分（星级）'],
    'info.region': ['Region', 'Région', 'Región', 'Região', 'Region', 'Regione', '地域', '지역', '地区'],
    'info.playcount': ['Times played', 'Nombre de parties', 'Veces jugado', 'Vezes jogado',
                       'Anzahl gespielt', 'Volte giocato', 'プレイ回数', '플레이 횟수', '游玩次数'],
    'info.gametime': ['Time played', 'Temps de jeu', 'Tiempo jugado', 'Tempo jogado', 'Spielzeit',
                      'Tempo di gioco', 'プレイ時間', '플레이 시간', '游玩时间'],
    'info.lastplayed': ['Last played', 'Dernière partie', 'Última vez jugado', 'Última vez jogado',
                        'Zuletzt gespielt', 'Ultima partita', '最終プレイ', '마지막 플레이', '最近游玩'],
    'info.none': ['None', 'Aucun', 'Ninguno', 'Nenhum', 'Keine', 'Nessuno', 'なし', '없음', '无'],
}

# On-screen texts: follow the "Theme language" option (or the system language)
TELA = {
    'txt.total': ['{system:total} games', '{system:total} jeux', '{system:total} juegos',
                  '{system:total} jogos', '{system:total} Spiele', '{system:total} giochi',
                  '{system:total} タイトル', '게임 {system:total}개', '{system:total} 款游戏'],
    'txt.favorites': ['Favorites: {system:favorites}', 'Favoris : {system:favorites}',
                      'Favoritos: {system:favorites}', 'Favoritos: {system:favorites}',
                      'Favoriten: {system:favorites}', 'Preferiti: {system:favorites}',
                      'お気に入り：{system:favorites}', '즐겨찾기: {system:favorites}',
                      '收藏：{system:favorites}'],
    'txt.players': ['Players: ', 'Joueurs : ', 'Jugadores: ', 'Jogadores: ', 'Spieler: ',
                    'Giocatori: ', '人数：', '인원: ', '人数：'],
    'txt.playedA': ['Played ', 'Joué ', 'Jugado ', 'Jogado ', '', 'Giocato ', 'プレイ ', '플레이 ', '游玩 '],
    'txt.playedB': ['x', ' fois', ' veces', 'x', '× gespielt', ' volte', '回', '회', '次'],
}

# Collection tab names and the Favorites logo name (become outlines in the SVG)
ABAS = {
    'auto/auto-allgames': ['All Games', 'Tous les jeux', 'Todos los juegos', 'Todos os Jogos',
                           'Alle Spiele', 'Tutti i giochi', 'すべてのゲーム', '모든 게임', '全部游戏'],
    'auto/auto-favorites': ['Favorites', 'Favoris', 'Favoritos', 'Favoritos', 'Favoriten',
                            'Preferiti', 'お気に入り', '즐겨찾기', '收藏'],
}


def por_idioma(tabela):
    """{codigo: {chave: texto}}"""
    return {c: {k: v[i] for k, v in tabela.items()} for i, c in enumerate(CODIGOS)}
