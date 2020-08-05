if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_品質属性2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_品質属性2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_品質属性2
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
 *	関数名		: dbo.PM_K商品情報_品質属性2
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用品質属性２）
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
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 品質属性2独自項目 */
		,[M_DFS商品情報_品質一般].[原型バラ単位の重量規定]						AS [原型バラ単位の重量規定]
		,[M_DFS商品情報_品質一般].[原型バラ重量]								AS [原型バラ重量]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_幅]							AS [原型バラサイズ＜幅＞]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_高さ]							AS [原型バラサイズ＜高さ＞]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_奥行]							AS [原型バラサイズ＜奥行＞]
		,[M_DFS商品情報_品質一般].[原型バラの単品当たり入数目安]						AS [原型バラ単位当たりの入数目安]
		,[M_DFS商品情報_酒類_調理_価格].[召し上がり方_利用方法]						AS [召し上がり方・利用方法]
		,[M_DFS商品情報_品質一般].[製造者名]								AS [製造者名]
		,[M_DFS商品情報_品質一般].[製造者住所]								AS [製造者住所]
		,[M_DFS商品情報_品質一般].[製造者電話番号]							AS [製造者電話番号]
		,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[製造工場のアレルゲンコンタミ注意喚起]				AS [製造工場のアレルゲンコンタミ注意喚起]
		,[M_DFS商品情報_品質一般].[販売者名]								AS [販売者名]
		,[M_DFS商品情報_品質一般].[販売者住所]								AS [販売者住所]
		,[M_DFS商品情報_品質一般].[販売者電話番号]							AS [販売者電話番号]
		,[M_DFS商品情報_品質一般].[輸入者名]								AS [輸入者名]
		,[M_DFS商品情報_品質一般].[輸入者住所]								AS [輸入者住所]
		,[M_DFS商品情報_品質一般].[輸入者電話番号]							AS [輸入者電話番号]
		,[M_DFS商品情報_品質一般].[加工者名]								AS [加工者名]
		,[M_DFS商品情報_品質一般].[加工者住所]								AS [加工者住所]
		,[M_DFS商品情報_品質一般].[消費者問い合わせ先]							AS [消費者問合せ先]
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[推奨以下のアレルギー物質確認実施]='9' THEN '実施しない' ELSE '実施する' END	AS [推奨以下のアレルギー物質確認実施]
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='1' THEN '含む' ELSE '未設定' END) END		
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え区分]						AS [主原料の遺伝子組み換え区分]
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え表示の有無]					AS [主原料の遺伝子組み換え表示の有無]
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え義務表示]					AS [主原料の遺伝子組み換え義務表示]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算単位]					AS [計算用栄養成分：分析・計算単位]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算区分_栄養表示基準５項目]			AS [計算用栄養成分：分析・計算区分(栄養表示基準５項目)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：エネルギー_ｋｃａｌ])		AS [計算用栄養成分：エネルギー(kcal)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：たんぱく質_ｇ])			AS [計算用栄養成分：たんぱく質(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：脂質_ｇ])				AS [計算用栄養成分：脂質(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：炭水化物_ｇ])			AS [計算用栄養成分：炭水化物(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ナトリウム_ｍｇ])			AS [計算用栄養成分：ナトリウム(mg)]
		,CASE WHEN M_DFS商品情報_品質_栄養成分.栄養成分表示の有無='1' THEN '有り' ELSE '無し' END
		,M_DFS商品情報_品質_栄養成分.栄養成分強調表示
		,M_DFS商品情報_品質_栄養成分.[表示栄養成分：分析_計算単位]
		,M_DFS商品情報_品質_栄養成分.[表示栄養成分：分析_計算区分]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：エネルギー])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：たんぱく質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：脂質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：炭水化物])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ナトリウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：灰分])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：カリウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：カルシウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：マグネシウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：リン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：鉄])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：亜鉛])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：銅])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：マンガン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＡ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：レチノール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：α－カロテン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－カロテン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：クリプトキサンチン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－カロテン当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：レチノール当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＤ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＥ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：α－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：γ－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：δ－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＫ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ１])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ２])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ナイアシン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ６])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ１２])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：葉酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：パントテン酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＣ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：一価不飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：多価不飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：コレステロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：水溶性食物繊維])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：不溶性食物繊維])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：食物繊維総量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：糖質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：食塩相当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ショ糖])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：クロム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：セレン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ヨウ素])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビオチン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：糖類])
		,CASE WHEN M_DFS商品情報_品質_表示2.[容器材質表示の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示2.使用資材
		,M_DFS商品情報_品質_表示2.[使用資材_部位名]
		,CASE WHEN M_DFS商品情報_品質_表示1.[一括表示の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示1.[一括表示：名称区分]
		,M_DFS商品情報_品質_表示1.[一括表示：名称]
		,M_DFS商品情報_品質_表示2.[一括表示：原材料名]
		,M_DFS商品情報_品質_表示1.[一括表示：内容量]
		,M_DFS商品情報_品質_表示1.[内容量表示_カナ]
		,M_DFS商品情報_品質_表示1.[一括表示：固形量]
		,M_DFS商品情報_品質_表示1.[一括表示：内容総量]
		,M_DFS商品情報_品質_表示1.[一括表示：保存方法]
		,M_DFS商品情報_品質_表示2.[一括表示：原料原産地名]
		,M_DFS商品情報_品質_表示1.[一括表示：使用上の注意]
		,M_DFS商品情報_品質_表示1.[一括表示：使用方法]
		,M_DFS商品情報_品質_表示1.[一括表示：殺菌方法]
		,M_DFS商品情報_品質_表示1.[一括表示：凍結前加熱の有無]
		,M_DFS商品情報_品質_表示1.[一括表示：加熱調理の必要性]
		,M_DFS商品情報_品質_表示1.[一括表示：でん粉含有量]
		,M_DFS商品情報_品質_表示1.[一括表示：無脂乳固形分]
		,M_DFS商品情報_品質_表示1.[一括表示：乳脂肪分]
		,M_DFS商品情報_品質_表示1.[一括表示：期限]
		,M_DFS商品情報_品質_表示1.[一括表示：その他表示]
		,CASE WHEN M_DFS商品情報_品質_表示2.[産地表示対象原材料の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示2.[産地表示対象原材料の名称]
		,M_DFS商品情報_品質_表示2.[産地表示対象原材料の産地]
		,M_DFS商品情報_品質_表示2.[対象原材料に占める表示産地原材料の割合]
		,M_DFS商品情報_品質一般.[品質情報作成承認日]
		,CASE WHEN M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日]<>'' Then SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],1,4) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],5,2) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],7,2) Else '' End
		,CASE WHEN M_DFS商品情報_品質一般.[品質保持剤の有無]='1' Then '有り' Else '無し' END
		,CASE WHEN M_DFS商品情報_品質一般.[有機_特定栽培表示]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[警告_ＰＬ対応表示]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[病者用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[妊産婦、授乳婦用調製粉乳]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[乳幼児用調製粉乳]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[えん下困難者用食品_高齢者用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[特定保健用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[栄養機能食品]='1' Then '該当する' Else '該当しない' End
		,M_DFS商品情報_品質一般.[特別用途食品等の商品コメント]
		,M_DFS商品情報_品質_詳細2.[製造者のＰＬ保険加入内容]
		,M_DFS商品情報_品質_詳細2.[販売者のＰＬ保険加入内容]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算区分_栄養表示基準５項目以外]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：灰分_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：カリウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：カルシウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：マグネシウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：リン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：鉄_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：亜鉛_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：銅_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：マンガン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＡ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：レチノール_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：α－カロテン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－カロテン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：クリプトキサンチン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－カロテン当量_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：レチノール当量_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＤ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＥ_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：α－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：γ－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：δ－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＫ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ１_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ２_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ナイアシン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ６_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ１２_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：葉酸_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：パントテン酸_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＣ_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：一価不飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：多価不飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：コレステロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：水溶性食物繊維_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：不水溶性食物繊維_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：食物繊維総量_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：糖質_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：食塩相当量_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ショ糖_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：クロム_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：セレン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ヨウ素_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビオチン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：糖類_ｇ])
		,M_DFS商品情報_品質_詳細1.[原材料_個別]
		,M_DFS商品情報_品質_詳細1.[原材料_個別_の配合比率]
		,CASE WHEN M_DFS商品情報_品質_詳細1.[自社検査室の有無]='1' THEN 'あり' ELSE 'なし' END
		,CASE WHEN M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日]<>'' Then SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],1,4) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],5,2) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],7,2) Else '' End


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

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード =WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ ON
			(M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質一般 ON
			(M_DFS商品情報_品質一般.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_栄養成分 ON
			(M_DFS商品情報_品質_栄養成分.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細2 ON
			(M_DFS商品情報_品質_詳細2.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示1 ON
			(M_DFS商品情報_品質_表示1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示2 ON
			(M_DFS商品情報_品質_表示2.JIコード = WM_DFS検索結果.JIコード)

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

		/* 品質属性2独自項目 */
		,[M_DFS商品情報_品質一般].[原型バラ単位の重量規定]						AS [原型バラ単位の重量規定]
		,[M_DFS商品情報_品質一般].[原型バラ重量]								AS [原型バラ重量]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_幅]							AS [原型バラサイズ＜幅＞]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_高さ]							AS [原型バラサイズ＜高さ＞]
		,[M_DFS商品情報_品質一般].[原型バラサイズ_奥行]							AS [原型バラサイズ＜奥行＞]
		,[M_DFS商品情報_品質一般].[原型バラの単品当たり入数目安]						AS [原型バラ単位当たりの入数目安]
		,[M_DFS商品情報_酒類_調理_価格].[召し上がり方_利用方法]						AS [召し上がり方・利用方法]
		,[M_DFS商品情報_品質一般].[製造者名]								AS [製造者名]
		,[M_DFS商品情報_品質一般].[製造者住所]								AS [製造者住所]
		,[M_DFS商品情報_品質一般].[製造者電話番号]							AS [製造者電話番号]
		,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[製造工場のアレルゲンコンタミ注意喚起]				AS [製造工場のアレルゲンコンタミ注意喚起]
		,[M_DFS商品情報_品質一般].[販売者名]								AS [販売者名]
		,[M_DFS商品情報_品質一般].[販売者住所]								AS [販売者住所]
		,[M_DFS商品情報_品質一般].[販売者電話番号]							AS [販売者電話番号]
		,[M_DFS商品情報_品質一般].[輸入者名]								AS [輸入者名]
		,[M_DFS商品情報_品質一般].[輸入者住所]								AS [輸入者住所]
		,[M_DFS商品情報_品質一般].[輸入者電話番号]							AS [輸入者電話番号]
		,[M_DFS商品情報_品質一般].[加工者名]								AS [加工者名]
		,[M_DFS商品情報_品質一般].[加工者住所]								AS [加工者住所]
		,[M_DFS商品情報_品質一般].[消費者問い合わせ先]							AS [消費者問合せ先]
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[推奨以下のアレルギー物質確認実施]='9' THEN '実施しない' ELSE '実施する' END	AS [推奨以下のアレルギー物質確認実施]
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]='1' THEN '含む' ELSE '未設定' END) END
		,CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='2' THEN '含まない' ELSE (CASE WHEN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]='1' THEN '含む' ELSE '未設定' END) END		
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え区分]						AS [主原料の遺伝子組み換え区分]
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え表示の有無]					AS [主原料の遺伝子組み換え表示の有無]
		,M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.[主原料の遺伝子組み換え義務表示]					AS [主原料の遺伝子組み換え義務表示]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算単位]					AS [計算用栄養成分：分析・計算単位]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算区分_栄養表示基準５項目]			AS [計算用栄養成分：分析・計算区分(栄養表示基準５項目)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：エネルギー_ｋｃａｌ])		AS [計算用栄養成分：エネルギー(kcal)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：たんぱく質_ｇ])			AS [計算用栄養成分：たんぱく質(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：脂質_ｇ])				AS [計算用栄養成分：脂質(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：炭水化物_ｇ])			AS [計算用栄養成分：炭水化物(g)]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ナトリウム_ｍｇ])			AS [計算用栄養成分：ナトリウム(mg)]
		,CASE WHEN M_DFS商品情報_品質_栄養成分.栄養成分表示の有無='1' THEN '有り' ELSE '無し' END
		,M_DFS商品情報_品質_栄養成分.栄養成分強調表示
		,M_DFS商品情報_品質_栄養成分.[表示栄養成分：分析_計算単位]
		,M_DFS商品情報_品質_栄養成分.[表示栄養成分：分析_計算区分]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：エネルギー])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：たんぱく質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：脂質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：炭水化物])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ナトリウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：灰分])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：カリウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：カルシウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：マグネシウム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：リン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：鉄])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：亜鉛])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：銅])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：マンガン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＡ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：レチノール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：α－カロテン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－カロテン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：クリプトキサンチン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－カロテン当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：レチノール当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＤ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＥ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：α－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：β－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：γ－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：δ－トコフェロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＫ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ１])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ２])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ナイアシン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ６])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＢ１２])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：葉酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：パントテン酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビタミンＣ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：一価不飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：多価不飽和脂肪酸])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：コレステロール])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：水溶性食物繊維])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：不溶性食物繊維])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：食物繊維総量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：糖質])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：食塩相当量])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ショ糖])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：クロム])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：セレン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ヨウ素])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：ビオチン])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[表示栄養成分：糖類])
		,CASE WHEN M_DFS商品情報_品質_表示2.[容器材質表示の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示2.使用資材
		,M_DFS商品情報_品質_表示2.[使用資材_部位名]
		,CASE WHEN M_DFS商品情報_品質_表示1.[一括表示の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示1.[一括表示：名称区分]
		,M_DFS商品情報_品質_表示1.[一括表示：名称]
		,M_DFS商品情報_品質_表示2.[一括表示：原材料名]
		,M_DFS商品情報_品質_表示1.[一括表示：内容量]
		,M_DFS商品情報_品質_表示1.[内容量表示_カナ]
		,M_DFS商品情報_品質_表示1.[一括表示：固形量]
		,M_DFS商品情報_品質_表示1.[一括表示：内容総量]
		,M_DFS商品情報_品質_表示1.[一括表示：保存方法]
		,M_DFS商品情報_品質_表示2.[一括表示：原料原産地名]
		,M_DFS商品情報_品質_表示1.[一括表示：使用上の注意]
		,M_DFS商品情報_品質_表示1.[一括表示：使用方法]
		,M_DFS商品情報_品質_表示1.[一括表示：殺菌方法]
		,M_DFS商品情報_品質_表示1.[一括表示：凍結前加熱の有無]
		,M_DFS商品情報_品質_表示1.[一括表示：加熱調理の必要性]
		,M_DFS商品情報_品質_表示1.[一括表示：でん粉含有量]
		,M_DFS商品情報_品質_表示1.[一括表示：無脂乳固形分]
		,M_DFS商品情報_品質_表示1.[一括表示：乳脂肪分]
		,M_DFS商品情報_品質_表示1.[一括表示：期限]
		,M_DFS商品情報_品質_表示1.[一括表示：その他表示]
		,CASE WHEN M_DFS商品情報_品質_表示2.[産地表示対象原材料の有無]='1' Then '有り' Else '無し' End
		,M_DFS商品情報_品質_表示2.[産地表示対象原材料の名称]
		,M_DFS商品情報_品質_表示2.[産地表示対象原材料の産地]
		,M_DFS商品情報_品質_表示2.[対象原材料に占める表示産地原材料の割合]
		,M_DFS商品情報_品質一般.[品質情報作成承認日]
		,CASE WHEN M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日]<>'' Then SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],1,4) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],5,2) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],7,2) Else '' End
		,CASE WHEN M_DFS商品情報_品質一般.[品質保持剤の有無]='1' Then '有り' Else '無し' END
		,CASE WHEN M_DFS商品情報_品質一般.[有機_特定栽培表示]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[警告_ＰＬ対応表示]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[病者用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[妊産婦、授乳婦用調製粉乳]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[乳幼児用調製粉乳]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[えん下困難者用食品_高齢者用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[特定保健用食品]='1' Then '該当する' Else '該当しない' End
		,CASE WHEN M_DFS商品情報_品質一般.[栄養機能食品]='1' Then '該当する' Else '該当しない' End
		,M_DFS商品情報_品質一般.[特別用途食品等の商品コメント]
		,M_DFS商品情報_品質_詳細2.[製造者のＰＬ保険加入内容]
		,M_DFS商品情報_品質_詳細2.[販売者のＰＬ保険加入内容]
		,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：分析_計算区分_栄養表示基準５項目以外]
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：灰分_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：カリウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：カルシウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：マグネシウム_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：リン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：鉄_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：亜鉛_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：銅_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：マンガン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＡ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：レチノール_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：α－カロテン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－カロテン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：クリプトキサンチン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－カロテン当量_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：レチノール当量_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＤ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＥ_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：α－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：β－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：γ－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：δ－トコフェロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＫ_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ１_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ２_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ナイアシン_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ６_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＢ１２_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：葉酸_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：パントテン酸_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビタミンＣ_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：一価不飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：多価不飽和脂肪酸_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：コレステロール_ｍｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：水溶性食物繊維_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：不水溶性食物繊維_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：食物繊維総量_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：糖質_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：食塩相当量_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ショ糖_ｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：クロム_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：セレン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ヨウ素_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：ビオチン_μｇ])
		,convert(varchar,M_DFS商品情報_品質_栄養成分.[計算用栄養成分：糖類_ｇ])
		,M_DFS商品情報_品質_詳細1.[原材料_個別]
		,M_DFS商品情報_品質_詳細1.[原材料_個別_の配合比率]
		,CASE WHEN M_DFS商品情報_品質_詳細1.[自社検査室の有無]='1' THEN 'あり' ELSE 'なし' END
		,CASE WHEN M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日]<>'' Then SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],1,4) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],5,2) + '/' + SUBSTRING(M_DFS商品情報_品質_詳細1.[品質系_栄養情報の更新日],7,2) Else '' End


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

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード =WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ ON
			(M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質一般 ON
			(M_DFS商品情報_品質一般.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_栄養成分 ON
			(M_DFS商品情報_品質_栄養成分.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細1 ON
			(M_DFS商品情報_品質_詳細1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_詳細2 ON
			(M_DFS商品情報_品質_詳細2.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示1 ON
			(M_DFS商品情報_品質_表示1.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_品質_表示2 ON
			(M_DFS商品情報_品質_表示2.JIコード = WM_DFS検索結果.JIコード)

	ORDER BY
		WM_DFS検索結果.表示順

	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
