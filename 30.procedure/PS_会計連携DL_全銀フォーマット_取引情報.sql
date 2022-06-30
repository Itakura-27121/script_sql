SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_会計連携DL_全銀フォーマット_取引情報
GO

CREATE  PROCEDURE PS_会計連携DL_全銀フォーマット_取引情報
	@createDateTime		varchar(19),		/* 作成日時（yyyy/MM/dd HH:mm:ss） */
	@aspitId			varchar(60),		/* AspitID */
	@serverName         varchar(20),		/* サーバー名 */
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PS_会計連携DL_全銀フォーマット_取引情報]
 *  機能概要    : 全銀フォーマット出力に必要な取引先情報をセットする。
 *  引数        : @createDateTime : 作成日時（yyyy/MM/dd HH:mm:ss）
 *              : @aspitID        : AspitID
 *              : @serverName     : サーバー名
 *  戻り値      : エラーコード（正常時 0）
 *  備考        : 
 *  更新履歴    : Rev 22.6.28  V2A9-300 ファームバンキング対応（s-1133） 新規作成 by 鈴木
 ************************************************************************/
	
	--------------------------------------------
	-- 初期データ登録
	--------------------------------------------
	INSERT INTO WS_会計連携DL_全銀フォーマット_取引情報
	     ( [作成日時]
	     , [SESSIONID]
	     , [サーバー名]
	     , [企業CD]
	     , [店舗CD]
	     , [仕入先CD]
	     , [仕入先略称]
	     , [仕入先営業所CD]
	     , [営業所名称]
	     , [全銀フォーマット手数料区分]
	     , [データ取得元区分]
	     )
	SELECT DISTINCT TEMP.[作成日時]
	     , TEMP.[SESSIONID]
	     , TEMP.[サーバー名]
	     , TEMP.[企業CD]
	     , TEMP.[店舗CD]
	     , TEMP.[仕入先CD]
	     , [M_仕入先].[仕入先略称]
	     , TEMP.[仕入先営業所CD]
	     , IsNull([M_仕入先営業所].[営業所名称], '') AS 営業所名称
	     , [M_企業仕入先].[全銀フォーマット手数料区分]
	     , 0
	  FROM [W_一時保存_伝票データ] AS TEMP
	  LEFT JOIN
	       [M_仕入先] WITH(NOLOCK)
	    ON [M_仕入先].[仕入先CD] = TEMP.[仕入先CD]
	  LEFT JOIN
	       [M_仕入先営業所] WITH(NOLOCK)
	    ON [M_仕入先営業所].[仕入先CD] = TEMP.[仕入先CD]
	   AND [M_仕入先営業所].[営業所CD] = TEMP.[仕入先営業所CD]
	  LEFT JOIN
	       [M_企業仕入先] WITH(NOLOCK)
	    ON [M_企業仕入先].[企業CD] = TEMP.[企業CD]
	   AND [M_企業仕入先].[仕入先CD] = TEMP.[仕入先CD]
	 WHERE TEMP.[作成日時]   = @createDateTime
	   AND TEMP.[SESSIONID]  = @aspitId
	   AND TEMP.[サーバー名] = @serverName
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return
	
	
	--------------------------------------------
	-- マスタ設定から取引設定情報を取得
	--------------------------------------------
	UPDATE WS_会計連携DL_全銀フォーマット_取引情報
	   SET 被仕向銀行番号 = IsNull(優先1.取引銀行CD    , IsNull(優先2.取引銀行CD    , IsNull(優先3.請求元取引銀行CD    , 優先4.取引銀行CD    )))
	     , 被仕向支店番号 = IsNull(優先1.取引銀行支店CD, IsNull(優先2.取引銀行支店CD, IsNull(優先3.請求元取引銀行支店CD, 優先4.取引銀行支店CD)))
	     , 預金種目       = IsNull(優先1.預金種別      , IsNull(優先2.預金種別      , IsNull(優先3.請求元預金種別      , 優先4.預金種別      )))
	     , 口座番号       = IsNull(優先1.口座番号      , IsNull(優先2.口座番号      , IsNull(優先3.請求元口座番号      , 優先4.口座番号      )))
	     , 受取人名       = IsNull(優先1.口座名        , IsNull(優先2.口座名        , IsNull(優先3.請求元口座名        , 優先4.口座名        )))
	     , データ取得元区分 = 1
	  FROM WS_会計連携DL_全銀フォーマット_取引情報 AS TARGET
	  
	  --優先度① M_取引設定_営業所情報
	  LEFT JOIN
	       M_取引設定_営業所情報 AS 優先1 WITH(NOLOCK)
	    ON TARGET.[仕入先CD] = [優先1].[仕入先CD]
	   AND TARGET.[仕入先営業所CD] = [優先1].[営業所CD]
	   AND TARGET.[企業CD]   = [優先1].[企業CD]
	       --取引設定関連項目に設定漏れがあるレコードは対象外
	   AND [優先1].取引銀行CD <> 0
	   AND [優先1].取引銀行支店CD <> 0
	   AND [優先1].預金種別 <> 9
	   AND IsNull([優先1].口座番号, '') <> ''
	   AND IsNull([優先1].口座名, '') <> ''
	  
	  --優先度② M_仕入先営業所_振込先情報
	  LEFT JOIN
	       M_仕入先営業所_振込先情報 AS 優先2 WITH(NOLOCK)
	    ON TARGET.[仕入先CD] = [優先2].[仕入先CD]
	   AND TARGET.[仕入先営業所CD] = [優先2].[営業所CD]
	       --取引設定関連項目に設定漏れがあるレコードは対象外
	   AND [優先2].取引銀行CD <> 0
	   AND [優先2].取引銀行支店CD <> 0
	   AND [優先2].預金種別 <> 9
	   AND IsNull([優先2].口座番号, '') <> ''
	   AND IsNull([優先2].口座名, '') <> ''
	  
	  --優先度③ M_取引設定
	  LEFT JOIN
	       M_取引設定 AS 優先3 WITH(NOLOCK)
	    ON TARGET.[仕入先CD] = [優先3].[仕入先CD]
	   AND TARGET.[企業CD] = [優先3].[企業CD]
	       --取引設定関連項目に設定漏れがあるレコードは対象外
	   AND [優先3].請求元取引銀行CD <> 0
	   AND [優先3].請求元取引銀行支店CD <> 0
	   AND [優先3].請求元預金種別 <> 9
	   AND IsNull([優先3].請求元口座番号, '') <> ''
	   AND IsNull([優先3].請求元口座名, '') <> ''
	  
	  --優先度④ M_仕入先
	  LEFT JOIN
	       M_仕入先 AS 優先4 WITH(NOLOCK)
	    ON TARGET.[仕入先CD] = [優先4].[仕入先CD]
	       --取引設定関連項目に設定漏れがあるレコードは対象外
	   AND [優先4].取引銀行CD <> 0
	   AND [優先4].取引銀行支店CD <> 0
	   AND [優先4].預金種別 <> 9
	   AND IsNull([優先4].口座番号, '') <> ''
	   AND IsNull([優先4].口座名, '') <> ''

	 WHERE TARGET.[作成日時] = @createDateTime
	   AND TARGET.[SESSIONID] = @aspitId
	   AND TARGET.[サーバー名] = @serverName
	   --設定が取得できていない
	   AND TARGET.[データ取得元区分] = 0
	       --優先度①～④のいずれかに該当するデータが存在する明細のみ
	   AND (   [優先1].[仕入先CD] Is Not Null
	        Or [優先2].[仕入先CD] Is Not Null
	        Or [優先3].[仕入先CD] Is Not Null
	        Or [優先4].[仕入先CD] Is Not Null
	       )
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return
	
	
	--------------------------------------------
	-- 変換テーブルから取引設定情報を取得
	--------------------------------------------
	UPDATE WS_会計連携DL_全銀フォーマット_取引情報
	   SET 被仕向銀行番号 = [変換表1].[変換先ＣＤ]
	     , 被仕向支店番号 = [変換表2].[変換先ＣＤ]
	     , 預金種目       = [変換表3].[変換先ＣＤ]
	     , 口座番号       = [変換表4].[変換先ＣＤ]
	     , 受取人名       = [変換表5].[変換先ＣＤ]
	  FROM WS_会計連携DL_全銀フォーマット_取引情報 AS TARGET
	  
	  --変換表① 被仕向銀行番号
	  LEFT JOIN
	       M_会計連携変換区分表 AS 変換区分表1 WITH(NOLOCK)
	    ON [変換区分表1].[企業CD] = [TARGET].[企業CD]
	   AND [変換区分表1].[変換区分名] = (SELECT 項目名 FROM MNT_全銀フォーマット必須項目 WITH(NOLOCK) WHERE 項目区分 = 1)
	  LEFT JOIN
	       M_会計連携変換表 AS 変換表1 WITH(NOLOCK)
	    ON [変換表1].[企業CD] = [変換区分表1].[企業CD]
	   AND [変換表1].[変換区分] = [変換区分表1].[変換区分]
	   AND [変換表1].[変換元ＣＤ] = [TARGET].[計算列_仕入先CD_営業所CD]
	  
	  --変換表② 被仕向支店番号
	  LEFT JOIN
	       M_会計連携変換区分表 AS 変換区分表2 WITH(NOLOCK)
	    ON [変換区分表2].[企業CD] = [TARGET].[企業CD]
	   AND [変換区分表2].[変換区分名] = (SELECT 項目名 FROM MNT_全銀フォーマット必須項目 WITH(NOLOCK) WHERE 項目区分 = 2)
	  LEFT JOIN
	       M_会計連携変換表 AS 変換表2 WITH(NOLOCK)
	    ON [変換表2].[企業CD] = [変換区分表2].[企業CD]
	   AND [変換表2].[変換区分] = [変換区分表2].[変換区分]
	   AND [変換表2].[変換元ＣＤ] = [TARGET].[計算列_仕入先CD_営業所CD]
	  
	  --変換表③ 預金種目
	  LEFT JOIN
	       M_会計連携変換区分表 AS 変換区分表3 WITH(NOLOCK)
	    ON [変換区分表3].[企業CD] = [TARGET].[企業CD]
	   AND [変換区分表3].[変換区分名] = (SELECT 項目名 FROM MNT_全銀フォーマット必須項目 WITH(NOLOCK) WHERE 項目区分 = 3)
	  LEFT JOIN
	       M_会計連携変換表 AS 変換表3 WITH(NOLOCK)
	    ON [変換表3].[企業CD] = [変換区分表3].[企業CD]
	   AND [変換表3].[変換区分] = [変換区分表3].[変換区分]
	   AND [変換表3].[変換元ＣＤ] = [TARGET].[計算列_仕入先CD_営業所CD]
	  
	  --変換表④ 口座番号
	  LEFT JOIN
	       M_会計連携変換区分表 AS 変換区分表4 WITH(NOLOCK)
	    ON [変換区分表4].[企業CD] = [TARGET].[企業CD]
	   AND [変換区分表4].[変換区分名] = (SELECT 項目名 FROM MNT_全銀フォーマット必須項目 WITH(NOLOCK) WHERE 項目区分 = 4)
	  LEFT JOIN
	       M_会計連携変換表 AS 変換表4 WITH(NOLOCK)
	    ON [変換表4].[企業CD] = [変換区分表4].[企業CD]
	   AND [変換表4].[変換区分] = [変換区分表4].[変換区分]
	   AND [変換表4].[変換元ＣＤ] = [TARGET].[計算列_仕入先CD_営業所CD]
	   
	  --変換表⑤ 受取人名
	  LEFT JOIN
	       M_会計連携変換区分表 AS 変換区分表5 WITH(NOLOCK)
	    ON [変換区分表5].[企業CD] = [TARGET].[企業CD]
	   AND [変換区分表5].[変換区分名] = (SELECT 項目名 FROM MNT_全銀フォーマット必須項目 WITH(NOLOCK) WHERE 項目区分 = 5)
	  LEFT JOIN
	       M_会計連携変換表 AS 変換表5 WITH(NOLOCK)
	    ON [変換表5].[企業CD] = [変換区分表5].[企業CD]
	   AND [変換表5].[変換区分] = [変換区分表5].[変換区分]
	   AND [変換表5].[変換元ＣＤ] = [TARGET].[計算列_仕入先CD_営業所CD]
	   
	 WHERE TARGET.[作成日時] = @createDateTime
	   AND TARGET.[SESSIONID] = @aspitId
	   AND TARGET.[サーバー名] = @serverName
	   --設定が取得できていない
	   AND TARGET.[データ取得元区分] = 0
	   --変換表①～⑤の設定有無にかかわらず、一括で更新
	   /*
	   AND (   [変換表1].[変換先ＣＤ] Is Not Null
	        Or [変換表2].[変換先ＣＤ] Is Not Null
	        Or [変換表3].[変換先ＣＤ] Is Not Null
	        Or [変換表4].[変換先ＣＤ] Is Not Null
	        Or [変換表5].[変換先ＣＤ] Is Not Null
	       )
	    */
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return
	
	
	--------------------------------------------
	-- 変換表設定の取得結果を更新
	--------------------------------------------
	UPDATE WS_会計連携DL_全銀フォーマット_取引情報
	   SET [データ取得元区分] = 2
	 WHERE TARGET.[作成日時] = @createDateTime
	   AND TARGET.[SESSIONID] = @aspitId
	   AND TARGET.[サーバー名] = @serverName
	   --設定が取得できていない
	   AND TARGET.[データ取得元区分] = 0
	   --変換表で全項目の設定が取得できた
	   AND 被仕向銀行番号 Is Not Null
	   AND 被仕向支店番号 Is Not Null
	   AND 預金種目 Is Not Null
	   AND 口座番号 Is Not Null
	   AND 受取人名 Is Not Null
	
	
	--------------------------------------------
	-- エラー情報を更新①
	--------------------------------------------
	UPDATE WS_会計連携DL_全銀フォーマット_取引情報
	   SET [エラー区分]
	        = CASE WHEN (    被仕向銀行番号 Is Null
	                     AND 被仕向支店番号 Is Null
	                     AND 預金種目 Is Null
	                     AND 口座番号 Is Null
	                     AND 受取人名 Is Null
	                    )
	               THEN 1--マスタ設定が存在せず変換表も全く設定されてない
	               ELSE 2--マスタ設定が存在せず変換表が中途半端に設定されている
	           END 
	 WHERE [作成日時] = @createDateTime
	   AND [SESSIONID] = @aspitId
	   AND [サーバー名] = @serverName
	   --設定が取得できていない
	   AND [データ取得元区分] = 0
	
	
	--------------------------------------------
	-- エラー情報を更新②
	--------------------------------------------
	UPDATE WS_会計連携DL_全銀フォーマット_取引情報
	   SET [エラー区分] = 3
	  FROM WS_会計連携DL_全銀フォーマット_取引情報 AS TARGET
	 WHERE TARGET.[作成日時] = @createDateTime
	   AND TARGET.[SESSIONID] = @aspitId
	   AND TARGET.[サーバー名] = @serverName
	   --直前処理でエラー無し
	   AND [エラー区分] = 0
	   --設定が一致しているが手数料区分のみずれている
	   AND EXISTS
	       (SELECT 'X'
	          FROM WS_会計連携DL_全銀フォーマット_取引情報 AS TEMP
	         WHERE TARGET.[作成日時] = TEMP.[作成日時]
	           AND TARGET.[SESSIONID] = TEMP.[SESSIONID]
	           AND TARGET.[サーバー名] = TEMP.[サーバー名]
	           AND TARGET.[企業CD] = TEMP.[企業CD]
	           AND TARGET.[被仕向銀行番号] = TEMP.[被仕向銀行番号]
	           AND TARGET.[被仕向支店番号] = TEMP.[被仕向支店番号]
	           AND TARGET.[預金種目] = TEMP.[預金種目]
	           AND TARGET.[口座番号] = TEMP.[口座番号]
	           AND TARGET.[受取人名] = TEMP.[受取人名]
	         GROUP by
	               企業CD, 被仕向銀行番号 , 被仕向支店番号 ,預金種目,口座番号, 受取人名
	        HAVING MIN(全銀フォーマット手数料区分) <> MAX(全銀フォーマット手数料区分)
	       )
	
	
	--正常終了
	RETURN 0
	
	/* エラー時処理 */
	Error_Return:
		RETURN @@ERROR

END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 	
GO
