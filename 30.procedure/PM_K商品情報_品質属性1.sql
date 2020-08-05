if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_品質属性1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_品質属性1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_品質属性1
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
 *	関数名		: dbo.PM_K商品情報_品質属性1
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用品質属性１）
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
 *              : Rev 13.12.25 「製造年月日_賞味期限表示方法」部 バグ修正 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 17.2.28   国分商品情報無しかつJIコード指定有り時に「品質管理表示方法」が誤っている不具合修正 by 鈴木
 *              : Rev 17.11.13 No.17_065 一時的にアレルゲン項目は非表示に対応 by 矢俣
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

		/* 品質属性1独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法]) ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法]) END AS [品質管理表示方法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
		 ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分]) END AS [品質管理表示期間]		
		,[UM_K商品マスタ基本属性部].[予備エリア（６）] + [UM_K商品マスタ基本属性部].[予備エリア（７）] + [UM_K商品マスタ基本属性部].[予備エリア（８）] + CASE [UM_K商品マスタ基本属性部].[予備エリア（５）] WHEN 'Y' THEN '年' WHEN 'M'THEN 'ヶ月' WHEN 'D' THEN '日' END AS [フロチル品質管理表示期間]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS [米トレーサビリティ対象区分]
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、<br>') AS [伝達義務対象原材料名]
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、<br>'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS [産地情報伝達方法]
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、<br>') AS [米原料産地情報]
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='1' THEN '含む' ELSE '未設定' END) END		
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算単位]		AS [計算用栄養成分：分析・計算単位]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：エネルギー_ｋｃａｌ]	AS [計算用栄養成分：エネルギー(kcal)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：たんぱく質_ｇ]		AS [計算用栄養成分：たんぱく質(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：脂質_ｇ]		AS [計算用栄養成分：脂質(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：炭水化物_ｇ]		AS [計算用栄養成分：炭水化物(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ナトリウム_ｍｇ]	AS [計算用栄養成分：ナトリウム(mg)]
		--,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=196 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え区分]) AS [主原料の遺伝子組み換え区分]
		--,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=197 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え表示の有無]) AS [主原料の遺伝子組み換え表示の有無]
		--,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え義務表示] 		AS [主原料の遺伝子組み換え義務表示]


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

		LEFT JOIN M_DFS商品情報_品質一般 ON
			(M_DFS商品情報_品質一般.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ ON
			(M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_栄養成分 ON
			(M_DFS商品情報_品質_栄養成分.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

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

		/* 品質属性1独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法]) ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法]) END AS [品質管理表示方法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
		 ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分]) END AS [品質管理表示期間]	
		,[UM_K商品マスタ基本属性部].[予備エリア（６）] + [UM_K商品マスタ基本属性部].[予備エリア（７）] + [UM_K商品マスタ基本属性部].[予備エリア（８）] + CASE [UM_K商品マスタ基本属性部].[予備エリア（５）] WHEN 'Y' THEN '年' WHEN 'M'THEN 'ヶ月' WHEN 'D' THEN '日' END AS [フロチル品質管理表示期間]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS [米トレーサビリティ対象区分]
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、<br>') AS [伝達義務対象原材料名]
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、<br>'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS [産地情報伝達方法]
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、<br>') AS [米原料産地情報]
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='1' THEN '含む' ELSE '未設定' END) END
		--,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='1' THEN '含む' ELSE '未設定' END) END		
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算単位]		AS [計算用栄養成分：分析・計算単位]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：エネルギー_ｋｃａｌ]	AS [計算用栄養成分：エネルギー(kcal)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：たんぱく質_ｇ]		AS [計算用栄養成分：たんぱく質(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：脂質_ｇ]		AS [計算用栄養成分：脂質(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：炭水化物_ｇ]		AS [計算用栄養成分：炭水化物(g)]
		--,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ナトリウム_ｍｇ]	AS [計算用栄養成分：ナトリウム(mg)]
		--,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=196 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え区分]) AS [主原料の遺伝子組み換え区分]
		--,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=197 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え表示の有無]) AS [主原料の遺伝子組み換え表示の有無]
		--,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え義務表示] 		AS [主原料の遺伝子組み換え義務表示]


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

		LEFT JOIN M_DFS商品情報_品質一般 ON
			(M_DFS商品情報_品質一般.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ ON
			(M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_栄養成分 ON
			(M_DFS商品情報_品質_栄養成分.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

	ORDER BY
		WM_DFS検索結果.表示順

	END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
