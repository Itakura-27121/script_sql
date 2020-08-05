if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_営業属性]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_営業属性]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_営業属性
	@varBaseDate varchar(10)			/* 基準日 	*/
	,@varShiiresakiCd numeric(8,0)		/* 仕入先コード */
	,@varGroupCd varchar(3)				/* グループコード 	*/
	,@varJICode varchar(2000)			/* JIコード 	*/
	,@varSessionID varchar(20)			/* セッションID */
	,@varWorkDateTime varchar(19)		/* 作成日時 	*/
	,@varKaikeiUnit varchar(2)			/* 会計単位 	*/
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_K商品情報_営業属性
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用営業属性）
 *	引数		: varBaseDate		: 基準日
 *				: varShiiresakiCd	: 仕入先コード
 *				: varGroupCd		: グループコード
 *				: varJICode			: JIコード
 *				: varSessionID		: セッションID
 *				: varWorkDateTime	: 作成日時
 *				: varKaikeiUnit		: 会計単位
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 11.10.11 新規作成 by 土井
 *				: Rev 13.10.31 画像ファイル名 取得方法変更 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 ************************************************************************/
IF @varJICode = ''
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード] END		AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 営業属性独自項目 */
		,[UM_K商品マスタ営業用属性部].[発売地区]	AS [発売地区]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_表示2].[一括表示：原材料名] ELSE [UM_K商品マスタ営業用属性部].[原材料・添加物] END	AS [原材料及び添加物]
		,isnull([WUM_K商品SPスペックリスト].[SPスペック出力用1],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用2],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用3],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用4],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用5],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用6],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用7],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用8],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用9],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用10],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用11],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用12],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用13],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用14],'')	AS [ＳＰスペック]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品特徴_フル] ELSE CASE WHEN [UM_K商品マスタ営業用属性部].[メーカー商品コメント] IS NULL OR [UM_K商品マスタ営業用属性部].[メーカー商品コメント]='' THEN [UM_K商品マスタ営業用属性部].[MD商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] END END	AS [商品コメント]
		,[UM_K商品マスタ営業用属性部].[MDコメント]	AS [MDコメント]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[POPコメント] ELSE [UM_K商品マスタ営業用属性部].[POPコメント] END	AS [POPコメント]
		,LEN(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[POPコメント] ELSE [UM_K商品マスタ営業用属性部].[POPコメント] END)	AS [POPコメント文字数]
--		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[POPコメント]<>'' THEN convert(varchar(max),DATALENGTH(convert(varchar(max),[M_DFS商品情報_その他].[POPコメント]))) ELSE '' END) ELSE (CASE WHEN [UM_K商品マスタ営業用属性部].[POPコメント]<>'' THEN convert(varchar(max),DATALENGTH(convert(varchar(max),[UM_K商品マスタ営業用属性部].[POPコメント]))) ELSE '' END) END	AS [POPコメント文字数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[広告宣伝及びそのメディア] ELSE [UM_K商品マスタ営業用属性部].[広告宣伝及びそのメディア] END	AS [広告宣伝とメディア]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[導入予定小売業] ELSE [UM_K商品マスタ営業用属性部].[導入予定小売業] END				AS [導入予定小売業]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[他社競合品] ELSE [UM_K商品マスタ営業用属性部].[他社競合品] END					AS [他社競合品]
		,CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='2' Then '2：定番推奨アイテム' Else (CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='3' Then '3：新商品・ＨＯＴアイテム' Else (CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='4' Then '4：ＫＫスペシャルアイテム' Else '' End) End) End	AS [商品ポジショニング]
		,CASE WHEN [M_DFS商品情報_酒類_調理_価格].[揚げる]='1' Then '揚げる　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[電子レンジ]='1' Then '電子レンジ　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[フライパン]='1' Then 'フライパン　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[コンベクションオーブン]='1' Then 'コンベクションオーブン　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[湯煎]='1' Then '湯煎　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[煮る]='1' Then '煮る　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オーブントースター]='1' Then 'オーブントースター　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[自然解凍]='1' Then '自然解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[流水解凍]='1' Then '流水解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[冷蔵庫解凍]='1' Then '冷蔵庫解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[希釈]='1' Then '希釈' Else '' End 	AS [調理方法]


	FROM (SELECT * FROM WM_DFS検索結果 WHERE WM_DFS検索結果.SESSIONID = @varSessionID 
			AND WM_DFS検索結果.作成日時 = @varWorkDateTime 
			AND WM_DFS検索結果.JIコード  <> ''
			AND WM_DFS検索結果.表示順 <> 0 
			AND WM_DFS検索結果.選択ﾌﾗｸﾞ = 1) WM_DFS検索結果
		
		LEFT JOIN M_DFS商品情報_基本 ON
			(M_DFS商品情報_基本.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K商品マスタ基本属性部
			ON  UM_K商品マスタ基本属性部.仕入先CD       = @varShiiresakiCd
			AND UM_K商品マスタ基本属性部.グループコード = @varGroupCd
			AND UM_K商品マスタ基本属性部.JIコード       = WM_DFS検索結果.JIコード

		LEFT JOIN MNT_DFS画像PATH ON
			MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
			AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード

		LEFT JOIN UM_K商品マスタ営業用属性部 ON
			(UM_K商品マスタ営業用属性部.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K商品マスタ営業用属性部.JIコード = UM_K商品マスタ基本属性部.JIコード)

		LEFT JOIN WUM_K商品SPスペックリスト ON
			(WUM_K商品SPスペックリスト.SESSIONID = WM_DFS検索結果.SESSIONID 
			AND WUM_K商品SPスペックリスト.作成日時 = WM_DFS検索結果.作成日時
			AND WUM_K商品SPスペックリスト.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示2 ON
			(M_DFS商品情報_品質_表示2.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

	ORDER BY
		WM_DFS検索結果.表示順

	END

ELSE
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード] END		AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 営業属性独自項目 */
		,[UM_K商品マスタ営業用属性部].[発売地区]	AS [発売地区]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_表示2].[一括表示：原材料名] ELSE [UM_K商品マスタ営業用属性部].[原材料・添加物] END	AS [原材料及び添加物]
		,isnull([WUM_K商品SPスペックリスト].[SPスペック出力用1],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用2],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用3],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用4],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用5],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用6],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用7],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用8],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用9],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用10],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用11],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用12],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用13],'') + isnull([WUM_K商品SPスペックリスト].[SPスペック出力用14],'')	AS [ＳＰスペック]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品特徴_フル] ELSE CASE WHEN [UM_K商品マスタ営業用属性部].[メーカー商品コメント] IS NULL OR [UM_K商品マスタ営業用属性部].[メーカー商品コメント]='' THEN [UM_K商品マスタ営業用属性部].[MD商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] END END	AS [商品コメント]
		,[UM_K商品マスタ営業用属性部].[MDコメント]	AS [MDコメント]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[POPコメント] ELSE [UM_K商品マスタ営業用属性部].[POPコメント] END	AS [POPコメント]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[POPコメント]<>'' THEN convert(varchar(max),DATALENGTH(convert(varchar(max),[M_DFS商品情報_その他].[POPコメント]))) ELSE '' END) ELSE (CASE WHEN [UM_K商品マスタ営業用属性部].[POPコメント]<>'' THEN convert(varchar(max),DATALENGTH(convert(varchar(max),[UM_K商品マスタ営業用属性部].[POPコメント]))) ELSE '' END) END	AS [POPコメント文字数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[広告宣伝及びそのメディア] ELSE [UM_K商品マスタ営業用属性部].[広告宣伝及びそのメディア] END	AS [広告宣伝とメディア]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[導入予定小売業] ELSE [UM_K商品マスタ営業用属性部].[導入予定小売業] END				AS [導入予定小売業]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[他社競合品] ELSE [UM_K商品マスタ営業用属性部].[他社競合品] END					AS [他社競合品]
		,CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='2' Then '2：定番推奨アイテム' Else (CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='3' Then '3：新商品・ＨＯＴアイテム' Else (CASE WHEN [UM_K商品マスタ営業用属性部].[商品ポジショニング]='4' Then '4：ＫＫスペシャルアイテム' Else '' End) End) End	AS [商品ポジショニング]
		,CASE WHEN [M_DFS商品情報_酒類_調理_価格].[揚げる]='1' Then '揚げる　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[電子レンジ]='1' Then '電子レンジ　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[フライパン]='1' Then 'フライパン　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[コンベクションオーブン]='1' Then 'コンベクションオーブン　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[湯煎]='1' Then '湯煎　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[煮る]='1' Then '煮る　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オーブントースター]='1' Then 'オーブントースター　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[自然解凍]='1' Then '自然解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[流水解凍]='1' Then '流水解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[冷蔵庫解凍]='1' Then '冷蔵庫解凍　　' Else '' End + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[希釈]='1' Then '希釈' Else '' End 	AS [調理方法]


	FROM (SELECT * FROM WM_DFS検索結果 WHERE WM_DFS検索結果.SESSIONID = @varSessionID 
			AND WM_DFS検索結果.作成日時 = @varWorkDateTime 
			AND WM_DFS検索結果.JIコード = @varJICode) WM_DFS検索結果
		
		LEFT JOIN M_DFS商品情報_基本 ON
			(M_DFS商品情報_基本.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K商品マスタ基本属性部
			ON  UM_K商品マスタ基本属性部.仕入先CD       = @varShiiresakiCd
			AND UM_K商品マスタ基本属性部.グループコード = @varGroupCd
			AND UM_K商品マスタ基本属性部.JIコード       = WM_DFS検索結果.JIコード

		LEFT JOIN MNT_DFS画像PATH ON
			MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
			AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード

		LEFT JOIN UM_K商品マスタ営業用属性部 ON
			(UM_K商品マスタ営業用属性部.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K商品マスタ営業用属性部.JIコード = UM_K商品マスタ基本属性部.JIコード)

		LEFT JOIN WUM_K商品SPスペックリスト ON
			(WUM_K商品SPスペックリスト.SESSIONID = WM_DFS検索結果.SESSIONID 
			AND WUM_K商品SPスペックリスト.作成日時 = WM_DFS検索結果.作成日時
			AND WUM_K商品SPスペックリスト.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示2 ON
			(M_DFS商品情報_品質_表示2.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

	ORDER BY
		WM_DFS検索結果.表示順

	END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
