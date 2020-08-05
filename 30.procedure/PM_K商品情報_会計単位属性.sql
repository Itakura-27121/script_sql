if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_会計単位属性]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_会計単位属性]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_会計単位属性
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
 *	関数名		: dbo.
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用会計情報）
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
 *				: Rev 13.09.18 「価格改定日」項目名称変更 by 内田
 *				: Rev 13.10.31 画像ファイル名 取得方法変更 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 17.10.5 No.17_050 ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *  			: Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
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

		/* 会計属性独自項目 */
		,CASE WHEN @varKaikeiUnit <> '' THEN @varKaikeiUnit + '：' + [UM_K会計単位マスタ].[会計単位名] ELSE '' END	AS [会計単位]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ会計単位別属性部].[会計単位商品部門] END	AS [会計単位商品部門]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ会計単位別属性部].[ローカル統計コード]	END AS [ローカル統計コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日]<>'' Then SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],5,2) + '/' + SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],7,2) Else '' END END	AS [適用開始日]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ_新].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_新].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_新].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_新].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[旧_口座細分名漢字] END END AS [新_仕入先コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ_新].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_新].[新_仕入先名カナ] ELSE [UM_K仕入先マスタ_新].[旧_仕入先名カナ] END	END AS [新_仕入先名カナ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ_旧].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_旧].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_旧].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_旧].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[旧_口座細分名漢字] END END AS [旧_仕入先コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ_旧].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_旧].[新_仕入先名カナ] ELSE [UM_K仕入先マスタ_旧].[旧_仕入先名カナ] END	END AS [旧_仕入先名カナ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ].[郵便番号]<>'' THEN SUBSTRING([UM_K仕入先マスタ].[郵便番号],1,3) + '-' + SUBSTRING([UM_K仕入先マスタ].[郵便番号],4,4) ELSE '　' END END AS [郵便番号]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ].[住所漢字]	END								AS [住所漢字]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ].[電話番号] END								AS [電話番号]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価]	END					AS [新 バラ仕入単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価]  END				AS [新 バラ会員店単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価]	END					AS [新 バラ大卸単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価]	END					AS [新 バラ卸単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価５]	END					AS [新 バラ単価５]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価６]	END					AS [新 バラ単価６]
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
		 END AS [新_バラ小売単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース仕入単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース会員店単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース大卸単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース卸単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価５] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価６] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース小売単価] END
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
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_箱代] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_瓶・樽代] END
		,'　'	AS [チャネル]
		,'　'	AS [率]
		,'　'	AS [単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ会計単位別属性部].[更新日]<>'' Then	SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],5,2) + '/' + SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],7,2) Else '' END	END		AS [最終更新日]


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

		LEFT JOIN UM_K商品マスタ仕入先別属性部 ON
			(UM_K商品マスタ仕入先別属性部.仕入先CD = @varShiiresakiCd
			AND UM_K商品マスタ仕入先別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
			AND UM_K商品マスタ仕入先別属性部.会計単位 = @varKaikeiUnit)

		LEFT JOIN UM_K商品マスタ会計単位別属性部 ON
			(UM_K商品マスタ会計単位別属性部.仕入先CD = @varShiiresakiCd
			AND UM_K商品マスタ会計単位別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
			AND UM_K商品マスタ会計単位別属性部.会計単位 = @varKaikeiUnit)

		LEFT JOIN UM_K会計単位マスタ ON
			(UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K会計単位マスタ.会計単位 = @varKaikeiUnit)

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

		LEFT JOIN UM_K仕入先マスタ ON
			(UM_K仕入先マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K仕入先マスタ.会計単位 = @varKaikeiUnit
			AND UM_K仕入先マスタ.仕入先コード = (CASE WHEN UM_K商品マスタ仕入先別属性部.新_適用開始日 <= Replace(@varBaseDate,'/','') THEN UM_K商品マスタ仕入先別属性部.新_仕入先コード ELSE UM_K商品マスタ仕入先別属性部.旧_仕入先コード END))

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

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

		/* 会計属性独自項目 */
		,CASE WHEN @varKaikeiUnit <> '' THEN @varKaikeiUnit + '：' + [UM_K会計単位マスタ].[会計単位名] ELSE '' END AS [会計単位]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ会計単位別属性部].[会計単位商品部門]	END					AS [会計単位商品部門]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ会計単位別属性部].[ローカル統計コード]	END					AS [ローカル統計コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日]<>'' Then SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],5,2) + '/' + SUBSTRING([UM_K商品マスタ仕入先別属性部].[新_適用開始日],7,2) Else '' END END	AS [適用開始日]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ_新].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_新].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_新].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_新].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_新].[旧_口座細分名漢字] END END AS [新_仕入先コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ_新].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_新].[新_仕入先名カナ] ELSE [UM_K仕入先マスタ_新].[旧_仕入先名カナ] END END	AS [新_仕入先名カナ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ_旧].[仕入先コード] + '：' + CASE WHEN [UM_K仕入先マスタ_旧].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_旧].[新_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[新_口座細分名漢字]	ELSE [UM_K仕入先マスタ_旧].[旧_社名・屋号漢字] + ' ' + [UM_K仕入先マスタ_旧].[旧_口座細分名漢字] END END AS [旧_仕入先コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ_旧].[新_適用開始日] <= Replace(@varBaseDate,'/','') THEN [UM_K仕入先マスタ_旧].[新_仕入先名カナ] ELSE [UM_K仕入先マスタ_旧].[旧_仕入先名カナ] END	END AS [旧_仕入先名カナ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K仕入先マスタ].[郵便番号]<>'' THEN SUBSTRING([UM_K仕入先マスタ].[郵便番号],1,3) + '-' + SUBSTRING([UM_K仕入先マスタ].[郵便番号],4,4) ELSE ' ' END END	AS [郵便番号]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ].[住所漢字]	END								AS [住所漢字]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K仕入先マスタ].[電話番号]	END								AS [電話番号]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価]	END					AS [新 バラ仕入単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価]	END					AS [新 バラ会員店単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価]	END					AS [新 バラ大卸単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価]	END						AS [新 バラ卸単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価５]	END						AS [新 バラ単価５]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価６]	END						AS [新 バラ単価６]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CONVERT(varchar, 			
				CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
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
		 )END AS [新_バラ小売単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース仕入単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース会員店単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース大卸単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース卸単価] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価５] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価６] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース小売単価] END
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
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[新_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] + CASE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] WHEN '1' THEN '：外税' WHEN '3' THEN '：内税' WHEN '7' THEN '：免税' WHEN '8' THEN '：不課税' WHEN '9' THEN '：非課税' ELSE '' END END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_箱代] END
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_瓶・樽代] END
		,'　'	AS [チャネル]
		,'　'	AS [率]
		,'　'	AS [単価]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ会計単位別属性部].[更新日]<>'' Then	SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],1,4) + '/' +  SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],5,2) + '/' + SUBSTRING([UM_K商品マスタ会計単位別属性部].[更新日],7,2) Else '' END	END		AS [最終更新日]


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

		LEFT JOIN UM_K商品マスタ仕入先別属性部 ON
			(UM_K商品マスタ仕入先別属性部.仕入先CD = @varShiiresakiCd
			AND UM_K商品マスタ仕入先別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
			AND UM_K商品マスタ仕入先別属性部.会計単位 = @varKaikeiUnit)

		LEFT JOIN UM_K商品マスタ会計単位別属性部 ON
			(UM_K商品マスタ会計単位別属性部.仕入先CD = @varShiiresakiCd
			AND UM_K商品マスタ会計単位別属性部.JIコード = UM_K商品マスタ基本属性部.JIコード
			AND UM_K商品マスタ会計単位別属性部.会計単位 = @varKaikeiUnit)

		LEFT JOIN UM_K会計単位マスタ ON
			(UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K会計単位マスタ.会計単位 = @varKaikeiUnit)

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

		LEFT JOIN UM_K仕入先マスタ ON
			(UM_K仕入先マスタ.仕入先CD = @varShiiresakiCd
			AND UM_K仕入先マスタ.会計単位 = @varKaikeiUnit
			AND UM_K仕入先マスタ.仕入先コード = (CASE WHEN UM_K商品マスタ仕入先別属性部.新_適用開始日 <= Replace(@varBaseDate,'/','') THEN UM_K商品マスタ仕入先別属性部.新_仕入先コード ELSE UM_K商品マスタ仕入先別属性部.旧_仕入先コード END))

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

	ORDER BY
		WM_DFS検索結果.表示順

	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
