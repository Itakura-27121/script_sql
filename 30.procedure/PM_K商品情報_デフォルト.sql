if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_デフォルト]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_デフォルト]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_デフォルト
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
 *	関数名		: dbo.PM_K商品情報_デフォルト
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用商品デフォルト）
 *	引数		: varBaseDate		: 基準日
 *				: varShiiresakiCd	: 仕入先コード
 *				: varGroupCd		: グループコード
 *				: varJICode			: JIコード
 *				: varSessionID		: セッションID
 *				: varWorkDateTime	: 作成日時
 *				: varKaikeiUnit		: 会計単位
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 13.09.18 新規作成 by 内田
 *				: Rev 16.2.5   統計部門の区分変更対応 by 鈴木
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修(PBサインの文言変更) by 藤本
 *              : Rev 17.10.5 No.17_050 ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *              : Rev 17.11.27 No.16_065 国分商品検索画面改修_2次 by 矢俣
 *              : Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 *              : Rev 21.12.13 No.210 商品情報検索機能のPBサイン仕様改修（s-1088）
 *              : Rev 24.9.27 V2A9-1079 商品情報検索システム PB商品項目の定義変更対応（s-1088） by 村山
 ************************************************************************/
BEGIN
SELECT
	/* 常時表示＆基本属性独自項目 */
	 [UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END	AS [入数]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [ＧＴＩＮコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[SDPコード] ELSE [UM_K商品マスタ基本属性部].[SDP商品コード] END	AS [ＳＤＰコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカーPVコード]
	,[UM_K商品マスタ基本属性部].[基本属性商品部門] + '：' + [UM_K商品部門マスタ].[商品部門漢字]	AS [商品部門]
	,convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_大]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_中]) + convert(varchar,[MNT_DFS商品カテゴリ].[カテゴリコード_小]) + '：' + [MNT_DFS商品カテゴリ].[分類名称]	AS [カテゴリー]
	,[UM_K統計マスタ].[統計部門] + CASE [UM_K統計マスタ].[統計部門] WHEN '0' THEN '：容器' WHEN '1' THEN '：非食品' WHEN '2' THEN '：加食' WHEN '3' THEN '：酒類' WHEN '4' THEN '：麦酒' WHEN '5' THEN '：チルド' WHEN '6' THEN '：冷凍' WHEN '7' THEN '：菓子' WHEN '8' THEN '：冷菓' WHEN '9' THEN '：ビアテイスト' ELSE '' END AS [統計部門]
	,[UM_K商品マスタ基本属性部].[統計コード] + '：' + [UM_K統計マスタ].[統計漢字名称]		AS [統計コード]
	,[UM_K予算マスタ].[予算グループコード] + '：' + [UM_K予算グループマスタ].[予算グループ名] AS [予算グループコード]
	,[UM_K予算マスタ].[予算管理コード] + '：' + [UM_K予算管理マスタ].[予算管理名] AS [予算管理]
	,[UM_K統計マスタ].[予算コード] + '：' + [UM_K予算マスタ].[予算名] AS [予算コード]
	,[UM_K商品マスタ基本属性部].[メーカーコード] + '：' + [UM_Kメーカーマスタ].[メーカー漢字名称]	AS [メーカーコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_ITF].[パック_中装_単品入数]) + '×' + convert(varchar,[M_DFS商品情報_ITF].[ボール数]) + '　(荷合せは' + convert(varchar,[M_DFS商品情報_ITF].[荷合せ数]) + ')' ELSE convert(varchar,[UM_K商品マスタ基本属性部].[ボール内入数]) + '×' + convert(varchar,[UM_K商品マスタ基本属性部].[ボール数]) + '　(荷合せは' + convert(varchar,[UM_K商品マスタ基本属性部].[荷合せ数]) + ')' END	AS [荷姿]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[内容物容器形態コード] ELSE [UM_K商品マスタ基本属性部].[内容物容器形態コード] END + '：' + 容器形態.名称	AS [容器形態]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_基本].[内容量]) + IsNull(' ' + [総内容量単位].[名称], '') ELSE convert(varchar,[UM_K商品マスタ基本属性部].[総内容量]) + IsNull(' ' + [総内容量単位].[名称], '') END AS [容量]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END	AS [バラ重量]
	,[M_DFS商品情報_基本].[固形量]			AS [固形重量]
	/* 品質属性1独自項目 */
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
	 ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分]) END AS [鮮度管理]		
	/* 基本属性独自項目 */
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN ISNULL([M_DFS商品情報_基本].[原産国コード],'') = '' THEN '' ELSE ([M_DFS商品情報_基本].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' ELSE '' END) END ELSE CASE WHEN ISNULL([UM_K商品マスタ基本属性部].[原産国コード],'') = '' THEN '' ELSE ([UM_K商品マスタ基本属性部].[原産国コード] + '：' + CASE WHEN [MNT_DFS原産国].[原産国] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE [MNT_DFS原産国].[原産国] END + CASE WHEN [UM_K商品マスタ基本属性部].[生産都道府県コード]<>'' THEN ' (' + [UM_K商品マスタ基本属性部].[生産都道府県コード] + ')' Else '' End) END END	AS [原産国]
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
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[定貫/不定貫フラグ] = '2' THEN '不定貫' ELSE '' END) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[不定貫サイン]='1' OR [UM_K商品マスタ基本属性部].[不定貫サイン]='5' THEN '不定貫' ELSE '' END) END AS [不定貫]
	/* ＩＴＦ属性独自項目 */
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END	AS [ケースサイズ：縦]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END	AS [ケースサイズ：横]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END	AS [ケースサイズ：高さ]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END	AS [バラサイズ：縦]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END	AS [バラサイズ：横]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END AS [バラサイズ：高さ]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END	AS [ボールサイズ：縦]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END	AS [ボールサイズ：横]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END	AS [ボールサイズ：高さ]
	/* 会計属性独自項目 */
	,CASE WHEN @varKaikeiUnit <> '' THEN @varKaikeiUnit + '：' + [UM_K会計単位マスタ].[会計単位名] ELSE '' END AS [会計単位]
	,[UM_K商品マスタ会計単位別属性部].[会計単位商品部門]						AS [会計単位商品部門]
	,CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日]<>'' Then SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],5,2) + '/' + SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],7,2) Else '' END	AS [価格改定日]
	,[UM_K仕入先マスタ_新].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_新].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_新].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_新].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[旧_口座細分名漢字] END AS [新_仕入先コード]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価]	 END					AS [新 バラ仕入単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価]	 END				AS [新 バラ会員店単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価] END						AS [新 バラ大卸単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価]	END						AS [新 バラ卸単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価５]	END						AS [新 バラ単価５]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価６]	END						AS [新 バラ単価６]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
		THEN NULL 
		ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
				THEN CASE WHEN ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
					THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価])
					ELSE CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
						THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格])
					END
				END
				ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
					THEN ''
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
						THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格])
					END
				END
			END
	 END AS [新 バラ小売単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース仕入単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース会員店単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース大卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価５] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価６] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース小売単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ_旧].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_旧].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_旧].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_旧].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[旧_口座細分名漢字] END END AS [旧_仕入先コード]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ会員店単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ大卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価５] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価６] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
		THEN NULL
		ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
				THEN CASE WHEN ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
					THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価])
					ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
						THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格])
					END
				END
				ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
					THEN ''
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
						THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[旧小売価格])
					END
				END
			END 
	END AS [旧_バラ小売単価]
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース仕入単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース会員店単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース大卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース卸単価] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース単価５] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース単価６] END
	,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース小売単価] END
	/* 品質属性1独自項目 */
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='1' THEN '○' ELSE '－' END) END
	,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='2' THEN '×' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='1' THEN '○' ELSE '－' END) END
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算単位]		AS [計算用栄養成分：分析・計算単位]
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：エネルギー_ｋｃａｌ]	AS [計算用栄養成分：エネルギー(kcal)]
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：たんぱく質_ｇ]		AS [計算用栄養成分：たんぱく質(g)]
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：脂質_ｇ]		AS [計算用栄養成分：脂質(g)]
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：炭水化物_ｇ]		AS [計算用栄養成分：炭水化物(g)]
	,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ナトリウム_ｍｇ]	AS [計算用栄養成分：ナトリウム(mg)]
	,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=196 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え区分]) AS [主原料の遺伝子組み換え区分]
	,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=197 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え表示の有無]) AS [主原料の遺伝子組み換え表示の有無]
	,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え義務表示] 		AS [主原料の遺伝子組み換え義務表示]
	/* 酒類属性独自項目 */
	,[UM_K商品マスタ基本属性部].[酒類種別コード] + ' ' + [UM_K商品マスタ基本属性部].[酒類度数コード] + (CASE WHEN [酒類度数].[名称] IS NULL THEN '' ELSE '：' + [酒類度数].[名称] END)	AS [種別度数]
	,[M_DFS商品情報_酒類_調理_価格].[酒類分類] + (CASE WHEN [酒類JII分類].[名称] IS NULL THEN '' ELSE '：' + [酒類JII分類].[名称] END)		AS [JII酒類分類]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) END	AS [味]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) END	AS [タイプⅠ]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) END	AS [タイプⅡ]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[エキス分] ELSE [UM_K商品マスタ基本属性部].[エキス分] END 			AS [エキス分]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[アルコール分] ELSE [UM_K商品マスタ基本属性部].[アルコール度数] END	AS [アルコール度数]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酸度] ELSE [UM_K商品マスタ基本属性部].[酸度] END 			AS [酸度]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[日本酒度]	ELSE [UM_K商品マスタ基本属性部].[日本酒度] END		AS [日本酒度]
	/* 基本属性独自項目 */
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) END	AS [リターナブルサイン]
	/* 会計属性独自項目 */
	,[UM_K商品マスタ仕入先別属性部].[新_箱代]
	,[UM_K商品マスタ仕入先別属性部].[新_瓶・樽代]
	/* 17.11.27追加 */
	,[MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END	AS [ケースサイズ：重量]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END	AS [バラサイズ：重量]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END	AS [ボールサイズ：重量]
	/* 20.7.31追加 */
	,IsNull([UM_K商品マスタ基本属性部].[予備エリア（１０）], '') + (CASE WHEN [KK消費税課税区分].[名称] IS NULL THEN '' ELSE '：' + [KK消費税課税区分].[名称] END)	AS [KK消費税課税区分]
	,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	      THEN ''
	      ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varBaseDate,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	  END AS [消費税率]
	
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

	LEFT JOIN M_DFS商品情報_その他 ON
		(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
		(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN M_DFS商品情報_品質_詳細1 ON
		(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN M_DFS商品情報_ITF ON
		(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN MNT_DFSマスタコードリスト AS 容器形態 ON
		(容器形態.システム識別 = 'F'
		AND 容器形態.識別CD = 0
		AND 容器形態.項目番号 = 27
		AND 容器形態.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.内容物容器形態コード) ELSE convert(int,UM_K商品マスタ基本属性部.内容物容器形態コード) END)

	LEFT JOIN MNT_DFSマスタコードリスト AS 総内容量単位 ON
		(総内容量単位.システム識別 = 'F'
		AND 総内容量単位.識別CD = 0
		AND 総内容量単位.項目番号 = 25
		AND 総内容量単位.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.内容量単位コード ELSE UM_K商品マスタ基本属性部.総内容量単位コード END)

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
		UM_K予算グループマスタ
		ON  UM_K予算グループマスタ.仕入先CD           = UM_K予算マスタ.仕入先CD
		AND UM_K予算グループマスタ.グループコード     = UM_K予算マスタ.グループコード
		AND UM_K予算グループマスタ.予算グループコード = UM_K予算マスタ.予算グループコード

	LEFT JOIN
		UM_K予算管理マスタ
		ON  UM_K予算管理マスタ.仕入先CD       = UM_K予算マスタ.仕入先CD
		AND UM_K予算管理マスタ.グループコード = UM_K予算マスタ.グループコード
		AND UM_K予算管理マスタ.予算管理コード = UM_K予算マスタ.予算管理コード

	LEFT JOIN UM_Kメーカーマスタ ON
		(UM_Kメーカーマスタ.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
		AND UM_Kメーカーマスタ.メーカーコード = UM_K商品マスタ基本属性部.メーカーコード)

	LEFT JOIN UM_K商品部門マスタ ON
		(UM_K商品部門マスタ.仕入先CD = @varShiiresakiCd
		AND UM_K商品部門マスタ.会計単位 = @varKaikeiUnit
		AND UM_K商品部門マスタ.商品部門 = UM_K商品マスタ基本属性部.基本属性商品部門)

	LEFT JOIN MNT_DFS原産国 ON
		(convert(int,MNT_DFS原産国.原産国コード) = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.原産国コード) ELSE convert(int,UM_K商品マスタ基本属性部.原産国コード) END)

	LEFT JOIN UM_K会計単位マスタ ON
		(UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
		AND UM_K会計単位マスタ.会計単位 = @varKaikeiUnit)

	LEFT JOIN UM_K商品マスタ会計単位別属性部 ON
		(UM_K商品マスタ会計単位別属性部.仕入先CD = @varShiiresakiCd
		AND UM_K商品マスタ会計単位別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
		AND UM_K商品マスタ会計単位別属性部.会計単位 = @varKaikeiUnit)

	LEFT JOIN UM_K商品マスタ仕入先別属性部 ON
		(UM_K商品マスタ仕入先別属性部.仕入先CD = @varShiiresakiCd
		AND UM_K商品マスタ仕入先別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
		AND UM_K商品マスタ仕入先別属性部.会計単位 = @varKaikeiUnit)

	LEFT JOIN UM_K仕入先マスタ UM_K仕入先マスタ_新 ON
		(UM_K仕入先マスタ_新.仕入先CD = @varShiiresakiCd
		AND UM_K仕入先マスタ_新.会計単位 = @varKaikeiUnit
		AND UM_K仕入先マスタ_新.仕入先CD = UM_K商品マスタ仕入先別属性部.仕入先CD
		AND UM_K仕入先マスタ_新.会計単位 = UM_K商品マスタ仕入先別属性部.会計単位
		AND UM_K仕入先マスタ_新.仕入先コード = UM_K商品マスタ仕入先別属性部.新_仕入先コード)

	LEFT JOIN UM_K仕入先マスタ UM_K仕入先マスタ_旧 ON
		(UM_K仕入先マスタ_旧.仕入先CD = @varShiiresakiCd
		AND UM_K仕入先マスタ_旧.会計単位 = @varKaikeiUnit
		AND UM_K仕入先マスタ_旧.仕入先CD = UM_K商品マスタ仕入先別属性部.仕入先CD
		AND UM_K仕入先マスタ_旧.会計単位 = UM_K商品マスタ仕入先別属性部.会計単位
		AND UM_K仕入先マスタ_旧.仕入先コード = UM_K商品マスタ仕入先別属性部.旧_仕入先コード)

	LEFT JOIN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ ON
		(M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN M_DFS商品情報_品質_栄養成分 ON
		(M_DFS商品情報_品質_栄養成分.JIコード = WM_DFS検索結果.JIコード)

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類JII分類 ON
		(酒類JII分類.システム識別 = 'F'
		AND 酒類JII分類.識別CD = 0
		AND 酒類JII分類.項目番号 = 111
		AND 酒類JII分類.コード = M_DFS商品情報_酒類_調理_価格.酒類分類)

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類大分類 ON
		(酒類大分類.システム識別 = 'K'
		AND 酒類大分類.識別CD = 0
		AND 酒類大分類.項目番号 = 101
		AND 酒類大分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード大 ELSE UM_K商品マスタ基本属性部.酒類分類コード大 END)

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類中分類 ON
		(酒類中分類.システム識別 = 'K'
		AND 酒類中分類.識別CD = 0
		AND 酒類中分類.項目番号 = 102
		AND 酒類中分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード中 ELSE UM_K商品マスタ基本属性部.酒類分類コード中 END)

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類小分類 ON
		(酒類小分類.システム識別 = 'K'
		AND 酒類小分類.識別CD = 0
		AND 酒類小分類.項目番号 = 103
		AND 酒類小分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード小 ELSE UM_K商品マスタ基本属性部.酒類分類コード小 END)

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類度数 ON
		(酒類度数.システム識別 = 'K'
		AND 酒類度数.識別CD = 0
		AND 酒類度数.項目番号 = 111
		AND 酒類度数.コード = UM_K商品マスタ基本属性部.酒類種別コード + UM_K商品マスタ基本属性部.酒類度数コード)

	LEFT JOIN MNT_DFSマスタコードリスト AS KK消費税課税区分 ON
		(KK消費税課税区分.システム識別 = 'K'
		AND KK消費税課税区分.識別CD = 0
		AND KK消費税課税区分.項目番号 = 301
		AND KK消費税課税区分.コード = UM_K商品マスタ基本属性部.[予備エリア（１０）])

	LEFT JOIN MNT_DFS画像PATH ON
		MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
		AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード
ORDER BY
	WM_DFS検索結果.表示順

END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO