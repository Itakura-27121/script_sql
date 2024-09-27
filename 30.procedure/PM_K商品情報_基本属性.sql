if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_基本属性]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_基本属性]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_基本属性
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
 *	関数名		: dbo.PM_K商品情報_基本属性
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用商品基本属性）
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
 *				: Rev 12.10.15 「予算グループ」の追加 by 吉村
 *				: Rev 13.09.18 項目名称、「PBサイン」の設定内容の変更 by 内田
 *				: Rev 13.10.31 画像ファイル名 取得方法変更 by tamura
 *				: Rev 16.2.5   統計部門の区分変更対応 by 鈴木
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 17.11.27 No.16_065 国分商品検索画面改修_2次 by 矢俣
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 *              : Rev 21.12.13 No.210 商品情報検索機能のPBサイン仕様改修（s-1088）
 *              :              No.275 商品情報検索 要注意仕入先仕様の改修（s-1127）by 鈴木
 *              : Rev 24.9.27 V2A9-1079 商品情報検索システム PB商品項目の定義変更対応（s-1088） by 村山
 ************************************************************************/
IF @varJICode = ''
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 基本属性独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日]='' OR [M_DFS商品情報_基本].[メーカー終売日] > Replace(@varBaseDate,'/','')) THEN '' ELSE '終売' END ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日]='' OR [UM_K商品マスタ基本属性部].[終売年月日] > Replace(@varBaseDate,'/','')) THEN '' ELSE '終売' END END	AS [終売]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_共通商品コード] ELSE [UM_K商品マスタ基本属性部].[パックJANコード] END	AS [パックＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_共通商品コード] ELSE [UM_K商品マスタ基本属性部].[ケースJANコード] END	AS [ケースＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [ＧＴＩＮ（ＩＴＦ）コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[SDPコード] ELSE [UM_K商品マスタ基本属性部].[SDP商品コード] END	AS [ＳＤＰコード]
		,CASE WHEN [UM_K要注意仕入先商品].[予備フラグ1]='1' THEN '要注意' ELSE '' END			AS [要注意仕入先商品]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END	AS [入数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_基本].[内容量]) + IsNull(' ' + [総内容量単位].[名称], '') ELSE convert(varchar,[UM_K商品マスタ基本属性部].[総内容量]) + IsNull(' ' + [総内容量単位].[名称], '') END AS [容量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_ITF].[パック_中装_単品入数]) + '×' + convert(varchar,[M_DFS商品情報_ITF].[ボール数]) + '　(荷合せは' + convert(varchar,[M_DFS商品情報_ITF].[荷合せ数]) + ')' ELSE convert(varchar,[UM_K商品マスタ基本属性部].[ボール内入数]) + '×' + convert(varchar,[UM_K商品マスタ基本属性部].[ボール数]) + '　(荷合せは' + convert(varchar,[UM_K商品マスタ基本属性部].[荷合せ数]) + ')' END	AS [荷姿]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END	AS [バラ重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END	AS [ボール重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END	AS [ケース重量]
		,[M_DFS商品情報_基本].[固形量]			AS [固形重量]
		,[UM_K商品マスタ基本属性部].[基本属性商品部門] + '：' + [UM_K商品部門マスタ].[商品部門漢字]	AS [商品部門]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[売場部門] + '：' + [売場部門].[名称] ELSE [UM_K商品マスタ基本属性部].[売場部門] + '：' + [売場部門].[名称] END	AS [売場部門]
		,convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_大]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_中]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_小]) + '：' + [MNT_DFS商品カテゴリ].[分類名称]	AS [カテゴリー]
		,[UM_K統計マスタ].[統計部門] + CASE [UM_K統計マスタ].[統計部門] WHEN '0' THEN '：容器' WHEN '1' THEN '：非食品' WHEN '2' THEN '：加食' WHEN '3' THEN '：酒類' WHEN '4' THEN '：麦酒' WHEN '5' THEN '：チルド' WHEN '6' THEN '：冷凍' WHEN '7' THEN '：菓子' WHEN '8' THEN '：冷菓' WHEN '9' THEN '：ビアテイスト' ELSE '' END AS [統計部門]
		,[UM_K商品マスタ基本属性部].[統計コード] + '：' + [UM_K統計マスタ].[統計漢字名称]		AS [統計コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[統計開始年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],7,2) Else '' End	AS [統計開始年月日]
		,[UM_K統計マスタ].[予算コード] + '：' + [UM_K予算マスタ].[予算名] AS [予算コード]
		,[UM_K予算マスタ].[予算管理コード] + '：' + [UM_K予算管理マスタ].[予算管理名] AS [予算管理コード]
		,[UM_K予算マスタ].[予算グループコード] + '：' + [UM_K予算グループマスタ].[予算グループ名] AS [予算グループコード]
		,[UM_K商品マスタ基本属性部].[メーカーコード] + '：' + [UM_Kメーカーマスタ].[メーカー漢字名称]	AS [メーカーコード]
		,[UM_Kメーカーマスタ].[メーカー名カナ]		AS [メーカー名カナ]
		,[UM_Kメーカーマスタ].[郵便番号]		AS [郵便番号]
		,[UM_Kメーカーマスタ].[メーカー住所漢字]	AS [メーカー住所漢字]
		,[UM_Kメーカーマスタ].[電話番号]		AS [電話番号]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END ELSE CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END END AS [業務・家庭用区分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格] ELSE [UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格] END	AS [新メーカー希望小売価格（バラ）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[旧小売価格] ELSE [UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格] END AS [旧メーカー希望小売価格（バラ）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN ISNULL([M_DFS商品情報_基本].[原産国コード],'') = '' THEN '' ELSE ([M_DFS商品情報_基本].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' ELSE '' END) END ELSE CASE WHEN ISNULL([UM_K商品マスタ基本属性部].[原産国コード],'') = '' THEN '' ELSE ([UM_K商品マスタ基本属性部].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' Else '' End) END END	AS [原産国／県]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_詳細1].[保存時温度帯区分] ELSE [UM_K商品マスタ基本属性部].[保存方法] END  + '：' + [保管].[名称]	AS [保管]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
		      THEN (CASE [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード]
		                 WHEN '1' THEN 'ＮＢ'
		                 WHEN '2' THEN '国分オリジナル商品'
		                 WHEN '3' THEN '留型'
		                 WHEN '4' THEN '手印'
		                 WHEN '7' THEN 'ＦＳ'
		                 WHEN '8' THEN '物流受託用'
		                 WHEN '9' THEN 'PB（企業PB）'
		                 ELSE ''
		             END )
		      ELSE (CASE [UM_K商品マスタ基本属性部].[PBサイン]
		                 WHEN '1' THEN 'ＮＢ'
		                 WHEN '2' THEN '国分オリジナル商品'
		                 WHEN '3' THEN '留型'
		                 WHEN '4' THEN '手印'
		                 WHEN '7' THEN 'ＦＳ'
		                 WHEN '8' THEN '物流受託用'
		                 WHEN '9' THEN 'PB（企業PB）'
		                 ELSE ''
		             END )
		  END AS [PBサイン]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) END	AS [容器回収]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[定貫/不定貫フラグ] = '2' THEN '不定貫' ELSE '' END) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[不定貫サイン]='1' OR [UM_K商品マスタ基本属性部].[不定貫サイン]='5' THEN '不定貫' ELSE '' END) END AS [不定貫サイン]		
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（２）], '') AS [デリカサイン]
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（３）], '') AS [ネット通販サイン]
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（５）], '') AS [フロチルサイン]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リニューアル日]<>'' Then SUBSTRING([M_DFS商品情報_その他].[リニューアル日],1,4) + '/' + SUBSTRING([M_DFS商品情報_その他].[リニューアル日],5,2) + '/' + SUBSTRING([M_DFS商品情報_その他].[リニューアル日],7,2) Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リニューアル日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],7,2) Else '' End) END	AS [リニューアル日]
		,CASE WHEN ([UM_K商品マスタ基本属性部].[JIコード] IS NULL) AND ([M_DFS商品情報_基本].[メーカー終売日]<>'') THEN SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],7,2) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[終売年月日]<>'' THEN SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],7,2) Else '' End) END	AS [終売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[有効年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],7,2) Else '' END	AS [有効日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[登録年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],7,2) Else '' END	AS [登録日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[基本情報更新日] >= [M_DFS商品情報_基本].[最新変更日付] AND [M_DFS商品情報_基本].[基本情報更新日] >= [M_DFS商品情報_その他].[JI更新日] THEN SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],7,2) ELSE CASE WHEN [M_DFS商品情報_基本].[最新変更日付] >= [M_DFS商品情報_基本].[基本情報更新日] AND [M_DFS商品情報_基本].[最新変更日付] >= [M_DFS商品情報_その他].[JI更新日] THEN SUBSTRING([M_DFS商品情報_基本].[最新変更日付],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[最新変更日付],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[最新変更日付],7,2) ELSE SUBSTRING([M_DFS商品情報_その他].[JI更新日],1,4) + '/' + SUBSTRING([M_DFS商品情報_その他].[JI更新日],5,2) + '/' + SUBSTRING([M_DFS商品情報_その他].[JI更新日],7,2) END END) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[更新日]<>'' Then	SUBSTRING([UM_K商品マスタ基本属性部].[更新日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ基本属性部].[更新日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[更新日],7,2) Else '' END) END	AS [最終更新日]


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

		LEFT JOIN M_DFS商品情報_画像 UM_K商品情報_画像 ON
			(UM_K商品情報_画像.共通商品コード = UM_K商品マスタ基本属性部.JANコード)

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_ITF ON
			(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K会計単位マスタ
			ON  UM_K会計単位マスタ.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K会計単位マスタ.会計単位 = @varKaikeiUnit

		LEFT JOIN
			UM_K要注意仕入先商品
			ON UM_K要注意仕入先商品.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K要注意仕入先商品.会計単位 = CASE WHEN UM_K会計単位マスタ.予備エリア１ = '1' THEN @varKaikeiUnit ELSE '' END
			AND UM_K要注意仕入先商品.商品コード = UM_K商品マスタ基本属性部.国分商品コード

		LEFT JOIN MNT_DFSマスタコードリスト AS 総内容量単位 ON
			(総内容量単位.システム識別 = 'F'
			AND 総内容量単位.識別CD = 0
			AND 総内容量単位.項目番号 = 25
			AND 総内容量単位.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.内容量単位コード ELSE UM_K商品マスタ基本属性部.総内容量単位コード END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 売場部門 ON
			(売場部門.システム識別 = 'J'
			AND 売場部門.識別CD = 0
			AND 売場部門.項目番号 = 35
			AND 売場部門.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_その他.売場部門) ELSE convert(int,UM_K商品マスタ基本属性部.売場部門) END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 保管 ON
			(保管.システム識別 = 'F'
			AND 保管.識別CD = 0
			AND 保管.項目番号 = 28
			AND 保管.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_品質_詳細1.保存時温度帯区分 ELSE UM_K商品マスタ基本属性部.保存方法 END)

		LEFT JOIN MNT_DFS商品カテゴリ ON
			(MNT_DFS商品カテゴリ.レコード種別 = 3
			AND MNT_DFS商品カテゴリ.カテゴリコード_大 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_大] ELSE UM_K商品マスタ基本属性部.カテゴリーコード大 END
			AND MNT_DFS商品カテゴリ.カテゴリコード_中 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_中] ELSE UM_K商品マスタ基本属性部.カテゴリーコード中 END
			AND MNT_DFS商品カテゴリ.カテゴリコード_小 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_小] ELSE UM_K商品マスタ基本属性部.カテゴリーコード小 END)

		LEFT JOIN
			UM_K統計マスタ
			ON  UM_K統計マスタ.仕入先CD       = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K統計マスタ.グループコード = UM_K商品マスタ基本属性部.グループコード
			AND UM_K統計マスタ.統計コード     = UM_K商品マスタ基本属性部.統計コード

		LEFT JOIN
			UM_K予算マスタ
			ON  UM_K予算マスタ.仕入先CD       = UM_K統計マスタ.仕入先CD
			AND UM_K予算マスタ.グループコード = UM_K統計マスタ.グループコード
			AND UM_K予算マスタ.予算コード     = UM_K統計マスタ.予算コード

		LEFT JOIN
			UM_K予算管理マスタ
			ON  UM_K予算管理マスタ.仕入先CD       = UM_K予算マスタ.仕入先CD
			AND UM_K予算管理マスタ.グループコード = UM_K予算マスタ.グループコード
			AND UM_K予算管理マスタ.予算管理コード = UM_K予算マスタ.予算管理コード

		LEFT JOIN
			UM_K予算グループマスタ
			ON  UM_K予算グループマスタ.仕入先CD           = UM_K予算マスタ.仕入先CD
			AND UM_K予算グループマスタ.グループコード     = UM_K予算マスタ.グループコード
			AND UM_K予算グループマスタ.予算グループコード = UM_K予算マスタ.予算グループコード

		LEFT JOIN UM_Kメーカーマスタ ON
			(UM_Kメーカーマスタ.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_Kメーカーマスタ.メーカーコード = UM_K商品マスタ基本属性部.メーカーコード)

		LEFT JOIN UM_K商品部門マスタ ON
			(UM_K商品部門マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K商品部門マスタ.会計単位 = @varKaikeiUnit
			AND UM_K商品部門マスタ.商品部門 = UM_K商品マスタ基本属性部.基本属性商品部門)

		LEFT JOIN MNT_DFS原産国 ON
			(convert(int,MNT_DFS原産国.原産国コード) = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.原産国コード) ELSE convert(int,UM_K商品マスタ基本属性部.原産国コード) END)

	ORDER BY
		WM_DFS検索結果.表示順

	END
ELSE
	BEGIN
	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 基本属性独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日]='' OR [M_DFS商品情報_基本].[メーカー終売日] > Replace(@varBaseDate,'/','')) THEN '' ELSE '終売' END ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日]='' OR [UM_K商品マスタ基本属性部].[終売年月日] > Replace(@varBaseDate,'/','')) THEN '' ELSE '終売' END END	AS [終売]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_共通商品コード] ELSE [UM_K商品マスタ基本属性部].[パックJANコード] END	AS [パックＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_共通商品コード] ELSE [UM_K商品マスタ基本属性部].[ケースJANコード] END	AS [ケースＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [ＧＴＩＮ（ＩＴＦ）コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[SDPコード] ELSE [UM_K商品マスタ基本属性部].[SDP商品コード] END	AS [ＳＤＰコード]
		,CASE WHEN [UM_K要注意仕入先商品].[予備フラグ1]='1' THEN '要注意' ELSE '' END			AS [要注意仕入先商品]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END	AS [入数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_基本].[内容量]) + IsNull(' ' + [総内容量単位].[名称], '') ELSE convert(varchar,[UM_K商品マスタ基本属性部].[総内容量]) + IsNull(' ' + [総内容量単位].[名称], '') END AS [容量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_ITF].[パック_中装_単品入数]) + '×' + convert(varchar,[M_DFS商品情報_ITF].[ボール数]) + '　(荷合せは' + convert(varchar,[M_DFS商品情報_ITF].[荷合せ数])+ ')' ELSE convert(varchar,[UM_K商品マスタ基本属性部].[ボール内入数]) + '×' + convert(varchar,[UM_K商品マスタ基本属性部].[ボール数]) + '　(荷合せは' + convert(varchar,[UM_K商品マスタ基本属性部].[荷合せ数])+ ')' END	AS [荷姿]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END	AS [バラ重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END	AS [ボール重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END	AS [ケース重量]
		,[M_DFS商品情報_基本].[固形量]			AS [固形重量]
		,[UM_K商品マスタ基本属性部].[基本属性商品部門] + '：' + [UM_K商品部門マスタ].[商品部門漢字]	AS [商品部門]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[売場部門] + '：' + [売場部門].[名称] ELSE [UM_K商品マスタ基本属性部].[売場部門] + '：' + [売場部門].[名称] END	AS [売場部門]
		,convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_大]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_中]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_小]) + '：' + [MNT_DFS商品カテゴリ].[分類名称]	AS [カテゴリー]
		,[UM_K統計マスタ].[統計部門] + CASE [UM_K統計マスタ].[統計部門] WHEN '0' THEN '：容器' WHEN '1' THEN '：非食品' WHEN '2' THEN '：加食' WHEN '3' THEN '：酒類' WHEN '4' THEN '：麦酒' WHEN '5' THEN '：チルド' WHEN '6' THEN '：冷凍' WHEN '7' THEN '：菓子' WHEN '8' THEN '：冷菓' WHEN '9' THEN '：ビアテイスト' ELSE '' END AS [統計部門]
		,[UM_K商品マスタ基本属性部].[統計コード] + '：' + [UM_K統計マスタ].[統計漢字名称]		AS [統計コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[統計開始年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[統計開始年月日],7,2) Else '' End	AS [統計開始年月日]
		,[UM_K統計マスタ].[予算コード] + '：' + [UM_K予算マスタ].[予算名] AS [予算コード]
		,[UM_K予算マスタ].[予算管理コード] + '：' + [UM_K予算管理マスタ].[予算管理名] AS [予算管理コード]
		,[UM_K予算マスタ].[予算グループコード] + '：' + [UM_K予算グループマスタ].[予算グループ名] AS [予算グループコード]
		,[UM_K商品マスタ基本属性部].[メーカーコード] + '：' + [UM_Kメーカーマスタ].[メーカー漢字名称]	AS [メーカーコード]
		,[UM_Kメーカーマスタ].[メーカー名カナ]		AS [メーカー名カナ]
		,[UM_Kメーカーマスタ].[郵便番号]		AS [郵便番号]
		,[UM_Kメーカーマスタ].[メーカー住所漢字]	AS [メーカー住所漢字]
		,[UM_Kメーカーマスタ].[電話番号]		AS [電話番号]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END ELSE CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END END AS [業務・家庭用区分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格] ELSE [UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格] END	AS [新メーカー希望小売価格（バラ）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[旧小売価格] ELSE [UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格] END AS [旧メーカー希望小売価格（バラ）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN ISNULL([M_DFS商品情報_基本].[原産国コード],'') = '' THEN '' ELSE ([M_DFS商品情報_基本].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' ELSE '' END) END ELSE CASE WHEN ISNULL([UM_K商品マスタ基本属性部].[原産国コード],'') = '' THEN '' ELSE ([UM_K商品マスタ基本属性部].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' Else '' End) END END	AS [原産国／県]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_詳細1].[保存時温度帯区分] ELSE [UM_K商品マスタ基本属性部].[保存方法] END  + '：' + [保管].[名称]	AS [保管]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
		      THEN (CASE [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード]
		                 WHEN '1' THEN 'ＮＢ'
		                 WHEN '2' THEN '国分オリジナル商品'
		                 WHEN '3' THEN '留型'
		                 WHEN '4' THEN '手印'
		                 WHEN '7' THEN 'ＦＳ'
		                 WHEN '8' THEN '物流受託用'
		                 WHEN '9' THEN 'PB（企業PB）'
		                 ELSE ''
		             END ) 
		      ELSE (CASE [UM_K商品マスタ基本属性部].[PBサイン]
		                 WHEN '1' THEN 'ＮＢ'
		                 WHEN '2' THEN '国分オリジナル商品'
		                 WHEN '3' THEN '留型'
		                 WHEN '4' THEN '手印'
		                 WHEN '7' THEN 'ＦＳ'
		                 WHEN '8' THEN '物流受託用'
		                 WHEN '9' THEN 'PB（企業PB）'
		                 ELSE ''
		             END )
		  END AS [PBサイン]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) END	AS [容器回収]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[定貫/不定貫フラグ] = '2' THEN '不定貫' ELSE '' END) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[不定貫サイン]='1' OR [UM_K商品マスタ基本属性部].[不定貫サイン]='5' THEN '不定貫' ELSE '' END) END AS [不定貫サイン]		
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（２）], '') AS [デリカサイン]
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（３）], '') AS [ネット通販サイン]
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（５）], '') AS [フロチルサイン]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リニューアル日]<>'' Then SUBSTRING([M_DFS商品情報_その他].[リニューアル日],1,4) + '/' + SUBSTRING([M_DFS商品情報_その他].[リニューアル日],5,2) + '/' + SUBSTRING([M_DFS商品情報_その他].[リニューアル日],7,2) Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リニューアル日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[リニューアル日],7,2) Else '' End) END	AS [リニューアル日]
		,CASE WHEN ([UM_K商品マスタ基本属性部].[JIコード] IS NULL) AND ([M_DFS商品情報_基本].[メーカー終売日]<>'') THEN SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],7,2) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[終売年月日]<>'' THEN SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],7,2) Else '' End) END	AS [終売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[有効年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[有効年月日],7,2) Else '' END	AS [有効日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[登録年月日]<>'' Then SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[登録年月日],7,2) Else '' END	AS [登録日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[基本情報更新日] >= [M_DFS商品情報_基本].[最新変更日付] AND [M_DFS商品情報_基本].[基本情報更新日] >= [M_DFS商品情報_その他].[JI更新日] THEN SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[基本情報更新日],7,2) ELSE CASE WHEN [M_DFS商品情報_基本].[最新変更日付] >= [M_DFS商品情報_基本].[基本情報更新日] AND [M_DFS商品情報_基本].[最新変更日付] >= [M_DFS商品情報_その他].[JI更新日] THEN SUBSTRING([M_DFS商品情報_基本].[最新変更日付],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[最新変更日付],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[最新変更日付],7,2) ELSE SUBSTRING([M_DFS商品情報_その他].[JI更新日],1,4) + '/' + SUBSTRING([M_DFS商品情報_その他].[JI更新日],5,2) + '/' + SUBSTRING([M_DFS商品情報_その他].[JI更新日],7,2) END END) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[更新日]<>'' Then	SUBSTRING([UM_K商品マスタ基本属性部].[更新日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ基本属性部].[更新日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[更新日],7,2) Else '' END) END	AS [最終更新日]


	FROM (SELECT * FROM WM_DFS検索結果 WHERE WM_DFS検索結果.SESSIONID = @varSessionID 
			AND WM_DFS検索結果.作成日時 = @varWorkDateTime 
			AND WM_DFS検索結果.JIコード  = @varJICode) WM_DFS検索結果
		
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

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_ITF ON
			(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K会計単位マスタ
			ON  UM_K会計単位マスタ.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K会計単位マスタ.会計単位 = @varKaikeiUnit

		LEFT JOIN
			UM_K要注意仕入先商品
			ON UM_K要注意仕入先商品.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K要注意仕入先商品.会計単位 = CASE WHEN UM_K会計単位マスタ.予備エリア１ = '1' THEN @varKaikeiUnit ELSE '' END
			AND UM_K要注意仕入先商品.商品コード = UM_K商品マスタ基本属性部.国分商品コード

		LEFT JOIN MNT_DFSマスタコードリスト AS 総内容量単位 ON
			(総内容量単位.システム識別 = 'F'
			AND 総内容量単位.識別CD = 0
			AND 総内容量単位.項目番号 = 25
			AND 総内容量単位.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.内容量単位コード ELSE UM_K商品マスタ基本属性部.総内容量単位コード END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 売場部門 ON
			(売場部門.システム識別 = 'J'
			AND 売場部門.識別CD = 0
			AND 売場部門.項目番号 = 35
			AND 売場部門.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_その他.売場部門) ELSE convert(int,UM_K商品マスタ基本属性部.売場部門) END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 保管 ON
			(保管.システム識別 = 'F'
			AND 保管.識別CD = 0
			AND 保管.項目番号 = 28
			AND 保管.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_品質_詳細1.保存時温度帯区分 ELSE UM_K商品マスタ基本属性部.保存方法 END)

		LEFT JOIN MNT_DFS商品カテゴリ ON
			(MNT_DFS商品カテゴリ.レコード種別 = 3
			AND MNT_DFS商品カテゴリ.カテゴリコード_大 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_大] ELSE UM_K商品マスタ基本属性部.カテゴリーコード大 END
			AND MNT_DFS商品カテゴリ.カテゴリコード_中 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_中] ELSE UM_K商品マスタ基本属性部.カテゴリーコード中 END
			AND MNT_DFS商品カテゴリ.カテゴリコード_小 = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.[カテゴリーコード_小] ELSE UM_K商品マスタ基本属性部.カテゴリーコード小 END)

		LEFT JOIN
			UM_K統計マスタ
			ON  UM_K統計マスタ.仕入先CD       = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K統計マスタ.グループコード = UM_K商品マスタ基本属性部.グループコード
			AND UM_K統計マスタ.統計コード     = UM_K商品マスタ基本属性部.統計コード

		LEFT JOIN
			UM_K予算マスタ
			ON  UM_K予算マスタ.仕入先CD       = UM_K統計マスタ.仕入先CD
			AND UM_K予算マスタ.グループコード = UM_K統計マスタ.グループコード
			AND UM_K予算マスタ.予算コード     = UM_K統計マスタ.予算コード

		LEFT JOIN
			UM_K予算管理マスタ
			ON  UM_K予算管理マスタ.仕入先CD       = UM_K予算マスタ.仕入先CD
			AND UM_K予算管理マスタ.グループコード = UM_K予算マスタ.グループコード
			AND UM_K予算管理マスタ.予算管理コード = UM_K予算マスタ.予算管理コード

		LEFT JOIN
			UM_K予算グループマスタ
			ON  UM_K予算グループマスタ.仕入先CD           = UM_K予算マスタ.仕入先CD
			AND UM_K予算グループマスタ.グループコード     = UM_K予算マスタ.グループコード
			AND UM_K予算グループマスタ.予算グループコード = UM_K予算マスタ.予算グループコード

		LEFT JOIN UM_Kメーカーマスタ ON
			(UM_Kメーカーマスタ.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_Kメーカーマスタ.メーカーコード = UM_K商品マスタ基本属性部.メーカーコード)

		LEFT JOIN UM_K商品部門マスタ ON
			(UM_K商品部門マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K商品部門マスタ.会計単位 = @varKaikeiUnit
			AND UM_K商品部門マスタ.商品部門 = UM_K商品マスタ基本属性部.基本属性商品部門)

		LEFT JOIN MNT_DFS原産国 ON
			(convert(int,MNT_DFS原産国.原産国コード) = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.原産国コード) ELSE convert(int,UM_K商品マスタ基本属性部.原産国コード) END)

	ORDER BY
		WM_DFS検索結果.表示順

	END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
