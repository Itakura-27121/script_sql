if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_消費税計算_伝票単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_消費税計算_伝票単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PW_消費税計算_伝票単位
	 @varCreateDateTime    nvarchar(26)
    ,@varAspitId           nvarchar(60)
	,@numTableIndex        numeric(1, 0) = 0
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PW_消費税計算_伝票単位]
 *  機能概要    : 伝票単位の消費税計算を実施（伝票データの作成）
 *  引数        : @varCreateDateTime : 作成日時
 *              : @varAspitID        : AspitID
 *              : @numTableIndex     : テーブルインデックス（規定値：0）
 *  戻り値      : 正常終了：0  デッドロック：2003  タイムアウト：2002  その他異常終了：2001
 *  備考        : 事前に以下テーブルに計算対象データの登録をしておく事
 *              :   ・W_消費税計算_伝票単位HF
 *              :   ・W_消費税計算_伝票単位MF
 *  更新履歴    : Rev 19.4.3   No.18_015 軽減税率対応(s-57) 新規作成 by 松尾
 *              : Rev 19.10.29 help-4787 伝票金額が計算できていない場合に自動リトライ by 鈴木
 *              : Rev 20.1.15  No.61 伝票金額が0円になる事象への対応(help-5029) by 鈴木
 *              : Rev 20.1.28  デッドロック発生時に自動リトライ by 鈴木
 ************************************************************************/
    DECLARE @strSQL                     NVARCHAR(MAX)   -- SQL文
	DECLARE @strParam                   NVARCHAR(MAX)   -- パラメータ
	DECLARE @errorCode                  INT             -- エラーコード
	DECLARE @strTargetTableHF           NVARCHAR(21)    -- 処理対象テーブル（ヘッダ）
	DECLARE @strTargetTableMF           NVARCHAR(21)    -- 処理対象テーブル（明細）
	DECLARE @retryCount                 INT             -- エラーコード
	DECLARE @numRtryCheckMoney          NUMERIC(16, 0)  -- リトライ要否確認用金額
	--M_ｺﾝﾄﾛｰﾙ の設定値
	DECLARE @strReducedTaxRateBeginDate VARCHAR(10)     -- 軽減税率開始日
	DECLARE @strNewTaxBeginDate         VARCHAR(10)     -- 新消費税開始日
	DECLARE @curOldTaxRate              MONEY           -- 旧消費税率
	DECLARE @curNewTaxRate              MONEY           -- 新消費税率
	DECLARE @curOldReducedTaxRate       MONEY           -- 旧軽減税率
	DECLARE @curNewReducedTaxRate       MONEY           -- 新軽減税率

	--処理対象テーブルの決定
	SET @strTargetTableHF = 'W_消費税計算_伝票単位HF'
	SET @strTargetTableMF = 'W_消費税計算_伝票単位MF'
	IF @numTableIndex > 0
	BEGIN
		SET @strTargetTableHF = @strTargetTableHF + '_発注締用_' + CONVERT(VARCHAR(1), @numTableIndex)
		SET @strTargetTableMF = @strTargetTableMF + '_発注締用_' + CONVERT(VARCHAR(1), @numTableIndex)
	END
    
	/*--------------------------------------------------------------------------------
	 *
	 * ■ 計算用情報の取得・更新
	 *
	 *--------------------------------------------------------------------------------*/
	--変数初期化
	SET @retryCount = 0
	
	--リトライする場合はここから
Retry_Point:

	--システム設定値を取得
	SELECT @strReducedTaxRateBeginDate = [軽減税率開始日]
	      ,@strNewTaxBeginDate         = [新消費税開始日]
		  ,@curOldTaxRate              = [旧消費税率]
		  ,@curNewTaxRate              = [新消費税率]
		  ,@curOldReducedTaxRate       = [旧軽減税率]
		  ,@curNewReducedTaxRate       = [新軽減税率]
      FROM [M_ｺﾝﾄﾛｰﾙ] WITH(NOLOCK)
	 WHERE [ID] = 1
    
	--ヘッダテーブルの日付項目を更新
	--  [TMP_新伝票データ登録開始日]         <- 軽減税率開始日を含む月度の開始日
	--  [TMP_インボイス対応消費税計算開始日] <- [IN_M企業仕入先_消費税計算方法切替月度]を含む月度の開始日
	--  [OUT_旧税率フラグ]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
    SET @strSQL = @strSQL + '   SET [TMP_新伝票データ登録開始日] = '
	SET @strSQL = @strSQL + '       LEFT(dbo.fn_GetGetsudoHanni2(dbo.fn_GetGetsudo(@reducedTaxRateBeginDate, [IN_M企業仕入先_締日], 1), [IN_M企業仕入先_締日], 1), 10) '
    SET @strSQL = @strSQL + '      ,[TMP_インボイス対応消費税計算開始日] = '
	SET @strSQL = @strSQL + '       LEFT(dbo.fn_GetGetsudoHanni2([IN_M企業仕入先_消費税計算方法切替月度], [IN_M企業仕入先_締日], 1), 10) '
	SET @strSQL = @strSQL + '      ,[OUT_旧税率フラグ] = '
	SET @strSQL = @strSQL + '       CASE WHEN [IN_基準日] < @reducedTaxRateBeginDate '
	SET @strSQL = @strSQL + '              OR ([IN_伝票区分] = 1 AND [IN_返品元年月] < LEFT(@reducedTaxRateBeginDate, 7)) '
	SET @strSQL = @strSQL + '              OR [IN_旧税率フラグ] = 1 '
	SET @strSQL = @strSQL + '            THEN 1 ELSE 0 '
	SET @strSQL = @strSQL + '       END '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	-- SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + ' @reducedTaxRateBeginDate VARCHAR(10)'
	SET @strParam = @strParam + ',@createDateTime NVARCHAR(26)'
	SET @strParam = @strParam + ',@aspitID NVARCHAR(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @reducedTaxRateBeginDate=@strReducedTaxRateBeginDate
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	--ヘッダテーブルで計算に必要な項目を更新
	--  [TMP_消費税計算方法区分]
	--  [OUT_消費税率]
	--  [OUT_消費税率_軽減]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
    SET @strSQL = @strSQL + '   SET [TMP_消費税計算方法区分] = '
	SET @strSQL = @strSQL + '       CASE WHEN [TMP_インボイス対応消費税計算開始日] <= [IN_基準日]'
	SET @strSQL = @strSQL + '            THEN CASE WHEN [IN_M企業仕入先_消費税計算方法区分] = 2 '
	SET @strSQL = @strSQL + '                      THEN 4 '   --インボイス対応計算方法（税込積上げ）
	SET @strSQL = @strSQL + '                      ELSE 3 '   --インボイス対応計算方法（税抜積上げ）
	SET @strSQL = @strSQL + '                  END '
	SET @strSQL = @strSQL + '            ELSE CASE WHEN @reducedTaxRateBeginDate <= [IN_基準日]'
	SET @strSQL = @strSQL + '                      THEN 2 '   --旧計算方法（軽減税率対応）
	SET @strSQL = @strSQL + '                      ELSE 1 '   --旧計算方法
	SET @strSQL = @strSQL + '                  END '
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '      ,[OUT_消費税率] = '
	SET @strSQL = @strSQL + '       CASE WHEN [OUT_旧税率フラグ] = 1 THEN 8 '
	SET @strSQL = @strSQL + '            WHEN [IN_基準日] < @newTaxBeginDate THEN @oldTaxRate '
	SET @strSQL = @strSQL + '            ELSE @newTaxRate '
	SET @strSQL = @strSQL + '       END '
    SET @strSQL = @strSQL + '      ,[OUT_消費税率_軽減] = '
	SET @strSQL = @strSQL + '       CASE WHEN [OUT_旧税率フラグ] = 1 THEN 8 '
	SET @strSQL = @strSQL + '            WHEN [IN_基準日] < @newTaxBeginDate THEN @oldReducedTaxRate '
	SET @strSQL = @strSQL + '            ELSE @newReducedTaxRate '
	SET @strSQL = @strSQL + '       END '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
    -- SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + ' @reducedTaxRateBeginDate VARCHAR(10)'
	SET @strParam = @strParam + ',@newTaxBeginDate VARCHAR(10)'
	SET @strParam = @strParam + ',@oldTaxRate MONEY'
	SET @strParam = @strParam + ',@newTaxRate MONEY'
	SET @strParam = @strParam + ',@oldReducedTaxRate MONEY'
	SET @strParam = @strParam + ',@newReducedTaxRate MONEY'
	SET @strParam = @strParam + ',@createDateTime NVARCHAR(26)'
	SET @strParam = @strParam + ',@aspitID NVARCHAR(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @reducedTaxRateBeginDate=@strReducedTaxRateBeginDate
	, @newTaxBeginDate=@strNewTaxBeginDate
	, @oldTaxRate=@curOldTaxRate
	, @newTaxRate=@curNewTaxRate
	, @oldReducedTaxRate=@curOldReducedTaxRate
	, @newReducedTaxRate=@curNewReducedTaxRate
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back
    
	/*--------------------------------------------------------------------------------
	 *
	 * ■ 明細テーブルのデータ登録
	 *
	 *--------------------------------------------------------------------------------*/

    --TMP_消費税率区分をセット
	--  [TMP_消費税率区分]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableMF
    SET @strSQL = @strSQL + '   SET [TMP_消費税率区分] = '
	SET @strSQL = @strSQL + '       CASE WHEN [OUT_旧税率フラグ] = 1'
	SET @strSQL = @strSQL + '            THEN 1' --旧税率（標準）に統一
	SET @strSQL = @strSQL + '            ELSE [IN_消費税率区分]'
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '    ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]  = @aspitId '
    --SQL実行
	SET @strParam = ''
    SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	--単価消費税、TMP項目を計算する
	--  [OUT_店舗税抜単価]
	--  [OUT_税抜単価]
	--  [OUT_店舗単価消費税]
	--  [OUT_単価消費税]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableMF
    SET @strSQL = @strSQL + '   SET [OUT_店舗税抜単価] = '
	SET @strSQL = @strSQL + '       CASE WHEN MF.[IN_消費税区分] = 1 '
	SET @strSQL = @strSQL + '            THEN MF.[IN_店舗単価] - dbo.fn_金額計算_単価消費税取得([IN_店舗単価] '
	SET @strSQL = @strSQL + '                                                                  ,CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END '
	SET @strSQL = @strSQL + '                                                                  ,MF.[IN_消費税区分] '
	SET @strSQL = @strSQL + '                                                                  ,HF.[IN_M企業仕入先_消費税端数処理区分]) '
	SET @strSQL = @strSQL + '            ELSE MF.[IN_店舗単価] '
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '      ,[OUT_税抜単価] = '
	SET @strSQL = @strSQL + '       CASE WHEN MF.[IN_消費税区分] = 1 '
	SET @strSQL = @strSQL + '            THEN MF.[IN_単価] - dbo.fn_金額計算_単価消費税取得([IN_単価] '
	SET @strSQL = @strSQL + '                                                              ,CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END '
	SET @strSQL = @strSQL + '                                                              ,MF.[IN_消費税区分] '
	SET @strSQL = @strSQL + '                                                              ,HF.[IN_M企業仕入先_消費税端数処理区分]) '
	SET @strSQL = @strSQL + '            ELSE MF.[IN_単価] '
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '      ,[OUT_店舗単価消費税] = '
	SET @strSQL = @strSQL + '       dbo.fn_金額計算_単価消費税取得([IN_店舗単価] '
	SET @strSQL = @strSQL + '                                     ,CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END '
	SET @strSQL = @strSQL + '                                     ,MF.[IN_消費税区分] '
	SET @strSQL = @strSQL + '                                     ,HF.[IN_M企業仕入先_消費税端数処理区分]) '
	SET @strSQL = @strSQL + '      ,[OUT_単価消費税] = '
	SET @strSQL = @strSQL + '       dbo.fn_金額計算_単価消費税取得([IN_単価] '
	SET @strSQL = @strSQL + '                                     ,CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END '
	SET @strSQL = @strSQL + '                                     ,MF.[IN_消費税区分] '
	SET @strSQL = @strSQL + '                                     ,HF.[IN_M企業仕入先_消費税端数処理区分]) '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '    ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]  = @aspitId '
    --SQL実行
	SET @strParam = ''
    SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back
    
	--金額項目を更新する
	--  [OUT_店舗仕入金額]
	--  [OUT_仕入金額]
	--  [TMP_インボイス計算_店舗仕入金額]
	--  [TMP_インボイス計算_仕入金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableMF
    SET @strSQL = @strSQL + '   SET [OUT_店舗仕入金額] = '
	SET @strSQL = @strSQL + '       dbo.fn_金額計算_整数端数処理(MF.[IN_店舗単価] * MF.[IN_仕入数量] '
	SET @strSQL = @strSQL + '                                   ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                   ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '      ,[OUT_仕入金額] = '
	SET @strSQL = @strSQL + '       dbo.fn_金額計算_整数端数処理(MF.[IN_単価] * MF.[IN_仕入数量] '
	SET @strSQL = @strSQL + '                                   ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                   ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '      ,[TMP_インボイス計算_店舗仕入金額] = '
	SET @strSQL = @strSQL + '       CASE [TMP_消費税計算方法区分] '
	SET @strSQL = @strSQL + '            WHEN 3 THEN dbo.fn_金額計算_整数端数処理(MF.[OUT_店舗税抜単価] * [IN_仕入数量] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '            WHEN 4 THEN dbo.fn_金額計算_整数端数処理((MF.[OUT_店舗税抜単価] + MF.[OUT_店舗単価消費税]) * [IN_仕入数量] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '            ELSE NULL '
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '      ,[TMP_インボイス計算_仕入金額] = '
	SET @strSQL = @strSQL + '       CASE [TMP_消費税計算方法区分] '
	SET @strSQL = @strSQL + '            WHEN 3 THEN dbo.fn_金額計算_整数端数処理(MF.[OUT_税抜単価] * [IN_仕入数量] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '            WHEN 4 THEN dbo.fn_金額計算_整数端数処理((MF.[OUT_税抜単価] + MF.[OUT_単価消費税]) * [IN_仕入数量] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数桁数] '
	SET @strSQL = @strSQL + '                                                    ,HF.[IN_M企業仕入先_合計端数処理区分]) '
	SET @strSQL = @strSQL + '            ELSE NULL '
	SET @strSQL = @strSQL + '       END '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '    ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]  = @aspitId '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*--------------------------------------------------------------------------------
	 *
	 * ■ ヘッダテーブルのデータ登録
	 *
	 *--------------------------------------------------------------------------------*/

	/*--------------------------------------------------------------------------------
	 * ▼消費税計算方法が「旧計算方法」の伝票のヘッダデータ登録
	 *--------------------------------------------------------------------------------*/

	--明細データを集計
	--  [OUT_店舗伝票合計金額]
	--  [OUT_店舗伝票外税対象金額]
	--  [OUT_店舗伝票内税消費税金額]
	--  [OUT_伝票合計金額]
	--  [OUT_伝票外税対象金額]
	--  [OUT_伝票内税消費税金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
    SET @strSQL = @strSQL + '   SET [OUT_店舗伝票合計金額]       = WK.店舗伝票合計金額 '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票外税対象金額]   = WK.店舗伝票外税対象金額 '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税消費税金額] = WK.店舗伝票内税消費税金額 '
	SET @strSQL = @strSQL + '     , [OUT_伝票合計金額]           = WK.伝票合計金額 '
	SET @strSQL = @strSQL + '     , [OUT_伝票外税対象金額]       = WK.伝票外税対象金額 '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税消費税金額]     = WK.伝票内税消費税金額 '
	
	--↓2019年10月度以降は値セット、それ以外はNULL
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税対象金額]   = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN WK.店舗伝票内税対象金額   ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税対象金額]       = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN WK.伝票内税対象金額       ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票非課税対象金額] = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN WK.店舗伝票非課税対象金額 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票非課税対象金額]     = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN WK.伝票非課税対象金額     ELSE NULL END '

	--↓2019年10月度以降は"0"、それ以外はNULL
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票外税対象金額_標準税率対象]   = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票外税対象金額_軽減税率対象]   = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票外税消費税金額_標準税率対象] = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票外税消費税金額_軽減税率対象] = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税対象金額_標準税率対象]   = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税対象金額_軽減税率対象]   = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税消費税金額_標準税率対象] = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_店舗伝票内税消費税金額_軽減税率対象] = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票外税対象金額_標準税率対象]       = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票外税対象金額_軽減税率対象]       = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票外税消費税金額_標準税率対象]     = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票外税消費税金額_軽減税率対象]     = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税対象金額_標準税率対象]       = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税対象金額_軽減税率対象]       = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税消費税金額_標準税率対象]     = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '     , [OUT_伝票内税消費税金額_軽減税率対象]     = CASE WHEN HF.[IN_基準日] >= HF.[TMP_新伝票データ登録開始日] THEN 0 ELSE NULL END '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN'
	SET @strSQL = @strSQL + '       (SELECT HF.[作成日時] '
	SET @strSQL = @strSQL + '             , HF.[AspitID] '
	SET @strSQL = @strSQL + '             , HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '             , HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '             , HF.[IN_伝票種類区分] '
	--                                    ↓金額
	SET @strSQL = @strSQL + '             , SUM(                                      MF.[OUT_店舗仕入金額]           ) AS 店舗伝票合計金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 0 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票外税対象金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 1 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票内税対象金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票非課税対象金額 '
	SET @strSQL = @strSQL + '             , SUM(                                      MF.[OUT_仕入金額]               ) AS 伝票合計金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 0 THEN MF.[OUT_仕入金額]     ELSE 0 END) AS 伝票外税対象金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 1 THEN MF.[OUT_仕入金額]     ELSE 0 END) AS 伝票内税対象金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[OUT_仕入金額]     ELSE 0 END) AS 伝票非課税対象金額 '
	--                                    ↓内税消費税（明細単位計算）
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 1 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_店舗仕入金額], HF.[OUT_消費税率], 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 店舗伝票内税消費税金額 '
	SET @strSQL = @strSQL + '             , SUM(CASE WHEN MF.[IN_消費税区分] = 1 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_仕入金額], HF.[OUT_消費税率], 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 伝票内税消費税金額 '
	SET @strSQL = @strSQL + '          FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + '         INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '            ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '           AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '           AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '         GROUP BY HF.[作成日時], HF.[AspitID], HF.[IN_企業CD], HF.[IN_企業伝票番号], HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '       ) AS WK '
	SET @strSQL = @strSQL + '    ON WK.[作成日時]         = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND WK.[AspitID]          = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業CD]        = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業伝票番号]  = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND WK.[IN_伝票種類区分]  = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時]               = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]                = @aspitId '
	SET @strSQL = @strSQL + '   AND HF.[TMP_消費税計算方法区分] = 1 '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back
    
	--伝票消費税額を計算
	--  [OUT_店舗伝票外税消費税金額]
	--  [OUT_伝票外税消費税金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
	SET @strSQL = @strSQL + '   SET [OUT_店舗伝票外税消費税金額] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票外税対象金額], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額]     = dbo.fn_金額計算_消費税額取得([OUT_伝票外税対象金額], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	SET @strSQL = @strSQL + '   AND [TMP_消費税計算方法区分] = 1 '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*--------------------------------------------------------------------------------
	 * ▼消費税計算方法が「旧計算方法（軽減税率対応）」の伝票のヘッダデータ登録
	 *--------------------------------------------------------------------------------*/

	--明細データを集計
	--  [OUT_店舗伝票合計金額]
	--  [OUT_店舗伝票外税対象金額_軽減税率対象]
	--  [OUT_店舗伝票外税対象金額_標準税率対象]
	--  [OUT_店舗伝票内税対象金額_軽減税率対象]
	--  [OUT_店舗伝票内税対象金額_標準税率対象]
	--  [OUT_店舗伝票内税消費税金額_軽減税率対象]
	--  [OUT_店舗伝票内税消費税金額_標準税率対象]
	--  [OUT_店舗伝票非課税対象金額]
	--  [OUT_伝票合計金額]
	--  [OUT_伝票外税対象金額_軽減税率対象]
	--  [OUT_伝票外税対象金額_標準税率対象]
	--  [OUT_伝票内税対象金額_軽減税率対象]
	--  [OUT_伝票内税対象金額_標準税率対象]
	--  [OUT_伝票内税消費税金額_軽減税率対象]
	--  [OUT_伝票内税消費税金額_標準税率対象]
	--  [OUT_伝票非課税対象金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
    SET @strSQL = @strSQL + '   SET [OUT_店舗伝票合計金額]                    = WK.店舗伝票合計金額 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税対象金額_軽減税率対象]   = WK.店舗伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税対象金額_標準税率対象]   = WK.店舗伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税対象金額_軽減税率対象]   = WK.店舗伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税対象金額_標準税率対象]   = WK.店舗伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税消費税金額_軽減税率対象] = WK.店舗伝票内税消費税金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税消費税金額_標準税率対象] = WK.店舗伝票内税消費税金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票非課税対象金額]              = WK.店舗伝票非課税対象金額 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票合計金額]                        = WK.伝票合計金額 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税対象金額_軽減税率対象]       = WK.伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税対象金額_標準税率対象]       = WK.伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税対象金額_軽減税率対象]       = WK.伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税対象金額_標準税率対象]       = WK.伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税消費税金額_軽減税率対象]     = WK.伝票内税消費税金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税消費税金額_標準税率対象]     = WK.伝票内税消費税金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票非課税対象金額]                  = WK.伝票非課税対象金額 '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN ( '
	SET @strSQL = @strSQL + '        SELECT HF.[作成日時] '
	SET @strSQL = @strSQL + '              ,HF.[AspitID] '
	SET @strSQL = @strSQL + '              ,HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '              ,HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '              ,HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '              ,SUM(MF.[OUT_店舗仕入金額]) AS 店舗伝票合計金額 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 0 AND MF.[TMP_消費税率区分] = 0 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 0 AND MF.[TMP_消費税率区分] = 1 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 0 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 1 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 0 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_店舗仕入金額], CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END, 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 店舗伝票内税消費税金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 1 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_店舗仕入金額], CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END, 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 店舗伝票内税消費税金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[OUT_店舗仕入金額] ELSE 0 END) AS 店舗伝票非課税対象金額 '
	SET @strSQL = @strSQL + '              ,SUM(MF.[OUT_仕入金額]) AS 伝票合計金額 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 0 AND MF.[TMP_消費税率区分] = 0 THEN MF.[OUT_仕入金額] ELSE 0 END) AS 伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 0 AND MF.[TMP_消費税率区分] = 1 THEN MF.[OUT_仕入金額] ELSE 0 END) AS 伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 0 THEN MF.[OUT_仕入金額] ELSE 0 END) AS 伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 1 THEN MF.[OUT_仕入金額] ELSE 0 END) AS 伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 0 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_仕入金額], CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END, 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 伝票内税消費税金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 1 AND MF.[TMP_消費税率区分] = 1 '
	SET @strSQL = @strSQL + '                        THEN dbo.fn_金額計算_消費税額取得(MF.[OUT_仕入金額], CASE WHEN MF.[TMP_消費税率区分] = 1 THEN HF.[OUT_消費税率] ELSE HF.[OUT_消費税率_軽減] END, 1, HF.[IN_M企業仕入先_消費税端数桁数], HF.[IN_M企業仕入先_消費税端数処理区分], HF.[TMP_インボイス対応消費税計算開始日], HF.[IN_基準日]) '
	SET @strSQL = @strSQL + '                        ELSE 0 '
	SET @strSQL = @strSQL + '                   END) AS 伝票内税消費税金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[OUT_仕入金額] ELSE 0 END) AS 伝票非課税対象金額 '
	SET @strSQL = @strSQL + '          FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + '         INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '            ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '           AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '           AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '         GROUP BY HF.[作成日時], HF.[AspitID], HF.[IN_企業CD], HF.[IN_企業伝票番号], HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '       ) AS WK '
	SET @strSQL = @strSQL + '    ON WK.[作成日時]         = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND WK.[AspitID]          = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業CD]        = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業伝票番号]  = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND WK.[IN_伝票種類区分]  = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時]               = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]                = @aspitId '
	SET @strSQL = @strSQL + '   AND HF.[TMP_消費税計算方法区分] = 2 '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	--伝票消費税額を計算
	--  [OUT_店舗伝票外税消費税金額_標準税率対象]
	--  [OUT_店舗伝票外税消費税金額_軽減税率対象]
	--  [OUT_伝票外税消費税金額_標準税率対象]
	--  [OUT_伝票外税消費税金額_軽減税率対象]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
	SET @strSQL = @strSQL + '   SET [OUT_店舗伝票外税消費税金額_標準税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票外税対象金額_標準税率対象], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税消費税金額_軽減税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票外税対象金額_軽減税率対象], [OUT_消費税率_軽減], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額_標準税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票外税対象金額_標準税率対象], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額_軽減税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票外税対象金額_軽減税率対象], [OUT_消費税率_軽減], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	SET @strSQL = @strSQL + '   AND [TMP_消費税計算方法区分] = 2 '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*--------------------------------------------------------------------------------
	 * ▼消費税計算方法が「インボイス対応計算方法」の伝票のヘッダデータ登録
	 *--------------------------------------------------------------------------------*/

	--明細データを集計
	--  [OUT_店舗伝票合計金額]
	--  [OUT_店舗伝票外税対象金額_軽減税率対象]
	--  [OUT_店舗伝票外税対象金額_標準税率対象]
	--  [OUT_店舗伝票内税対象金額_軽減税率対象]
	--  [OUT_店舗伝票内税対象金額_標準税率対象]
	--  [OUT_店舗伝票非課税対象金額]
	--  [OUT_伝票合計金額]
	--  [OUT_伝票外税対象金額_軽減税率対象]
	--  [OUT_伝票外税対象金額_標準税率対象]
	--  [OUT_伝票内税対象金額_軽減税率対象]
	--  [OUT_伝票内税対象金額_標準税率対象]
	--  [OUT_伝票非課税対象金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
    SET @strSQL = @strSQL + '   SET [OUT_店舗伝票合計金額]                    = WK.店舗伝票合計金額 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税対象金額_軽減税率対象]   = WK.店舗伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税対象金額_標準税率対象]   = WK.店舗伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税対象金額_軽減税率対象]   = WK.店舗伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税対象金額_標準税率対象]   = WK.店舗伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票非課税対象金額]              = WK.店舗伝票非課税対象金額 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票合計金額]                        = WK.伝票合計金額 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税対象金額_軽減税率対象]       = WK.伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税対象金額_標準税率対象]       = WK.伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税対象金額_軽減税率対象]       = WK.伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税対象金額_標準税率対象]       = WK.伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '      ,[OUT_伝票非課税対象金額]                  = WK.伝票非課税対象金額 '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + ' INNER JOIN ( '
	SET @strSQL = @strSQL + '        SELECT HF.[作成日時] '
	SET @strSQL = @strSQL + '              ,HF.[AspitID] '
	SET @strSQL = @strSQL + '              ,HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '              ,HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '              ,HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '              ,SUM(MF.[TMP_インボイス計算_店舗仕入金額]) AS 店舗伝票合計金額 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 3 AND MF.[TMP_消費税率区分] = 0 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_店舗仕入金額] ELSE 0 END) AS 店舗伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 3 AND MF.[TMP_消費税率区分] = 1 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_店舗仕入金額] ELSE 0 END) AS 店舗伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 4 AND MF.[TMP_消費税率区分] = 0 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_店舗仕入金額] ELSE 0 END) AS 店舗伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 4 AND MF.[TMP_消費税率区分] = 1 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_店舗仕入金額] ELSE 0 END) AS 店舗伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[TMP_インボイス計算_店舗仕入金額] ELSE 0 END) AS 店舗伝票非課税対象金額 '
	SET @strSQL = @strSQL + '              ,SUM(MF.[TMP_インボイス計算_仕入金額]) AS 伝票合計金額 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 3 AND MF.[TMP_消費税率区分] = 0 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_仕入金額] ELSE 0 END) AS 伝票外税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 3 AND MF.[TMP_消費税率区分] = 1 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_仕入金額] ELSE 0 END) AS 伝票外税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 4 AND MF.[TMP_消費税率区分] = 0 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_仕入金額] ELSE 0 END) AS 伝票内税対象金額_軽減税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN HF.[TMP_消費税計算方法区分] = 4 AND MF.[TMP_消費税率区分] = 1 AND [IN_消費税区分] <> 2 THEN MF.[TMP_インボイス計算_仕入金額] ELSE 0 END) AS 伝票内税対象金額_標準税率対象 '
	SET @strSQL = @strSQL + '              ,SUM(CASE WHEN MF.[IN_消費税区分] = 2 THEN MF.[TMP_インボイス計算_仕入金額] ELSE 0 END) AS 伝票非課税対象金額 '
	SET @strSQL = @strSQL + '          FROM ' + @strTargetTableHF + ' AS HF '
	SET @strSQL = @strSQL + '         INNER JOIN ' + @strTargetTableMF + ' AS MF '
	SET @strSQL = @strSQL + '            ON MF.[作成日時]        = HF.[作成日時] '
	SET @strSQL = @strSQL + '           AND MF.[AspitID]         = HF.[AspitID] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業CD]       = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '           AND MF.[IN_企業伝票番号] = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '           AND MF.[IN_伝票種類区分] = HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '         GROUP BY HF.[作成日時], HF.[AspitID], HF.[IN_企業CD], HF.[IN_企業伝票番号], HF.[IN_伝票種類区分] '
	SET @strSQL = @strSQL + '       ) AS WK '
	SET @strSQL = @strSQL + '    ON WK.[作成日時]         = HF.[作成日時] '
	SET @strSQL = @strSQL + '   AND WK.[AspitID]          = HF.[AspitID] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業CD]        = HF.[IN_企業CD] '
	SET @strSQL = @strSQL + '   AND WK.[IN_企業伝票番号]  = HF.[IN_企業伝票番号] '
	SET @strSQL = @strSQL + '   AND WK.[IN_伝票種類区分]  = HF.[IN_伝票種類区分] '
    SET @strSQL = @strSQL + ' WHERE HF.[作成日時]               = @createDateTime '
    SET @strSQL = @strSQL + '   AND HF.[AspitID]                = @aspitId '
	SET @strSQL = @strSQL + '   AND HF.[TMP_消費税計算方法区分] IN (3, 4) '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	--伝票消費税額を計算
	--  [OUT_店舗伝票外税消費税金額_標準税率対象]
	--  [OUT_店舗伝票外税消費税金額_軽減税率対象]
	--  [OUT_店舗伝票内税消費税金額_標準税率対象]
	--  [OUT_店舗伝票内税消費税金額_軽減税率対象]
	--  [OUT_伝票外税消費税金額_標準税率対象]
	--  [OUT_伝票外税消費税金額_軽減税率対象]
	--  [OUT_伝票内税消費税金額_標準税率対象]
	--  [OUT_伝票内税消費税金額_軽減税率対象]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
	SET @strSQL = @strSQL + '   SET [OUT_店舗伝票外税消費税金額_標準税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票外税対象金額_標準税率対象], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税消費税金額_軽減税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票外税対象金額_軽減税率対象], [OUT_消費税率_軽減], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税消費税金額_標準税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票内税対象金額_標準税率対象], [OUT_消費税率], 1, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税消費税金額_軽減税率対象] = dbo.fn_金額計算_消費税額取得([OUT_店舗伝票内税対象金額_軽減税率対象], [OUT_消費税率_軽減], 1, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額_標準税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票外税対象金額_標準税率対象], [OUT_消費税率], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額_軽減税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票外税対象金額_軽減税率対象], [OUT_消費税率_軽減], 0, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税消費税金額_標準税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票内税対象金額_標準税率対象], [OUT_消費税率], 1, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税消費税金額_軽減税率対象]     = dbo.fn_金額計算_消費税額取得([OUT_伝票内税対象金額_軽減税率対象], [OUT_消費税率_軽減], 1, [IN_M企業仕入先_消費税端数桁数], [IN_M企業仕入先_消費税端数処理区分], [TMP_インボイス対応消費税計算開始日], [IN_基準日]) '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	SET @strSQL = @strSQL + '   AND [TMP_消費税計算方法区分] IN (3, 4) '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*--------------------------------------------------------------------------------
	 * ▼消費税計算方法が「旧計算方法」以外の伝票のヘッダデータ更新
	 *--------------------------------------------------------------------------------*/

	--ヘッダの集計値を更新
	--  [OUT_店舗伝票外税対象金額]
	--  [OUT_店舗伝票外税消費税金額]
	--  [OUT_店舗伝票内税対象金額]
	--  [OUT_店舗伝票内税消費税金額]
	--  [OUT_伝票外税対象金額]
	--  [OUT_伝票外税消費税金額]
	--  [OUT_伝票内税対象金額]
	--  [OUT_伝票内税消費税金額]
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
	SET @strSQL = @strSQL + '   SET [OUT_店舗伝票外税対象金額]   = [OUT_店舗伝票外税対象金額_軽減税率対象] + [OUT_店舗伝票外税対象金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票外税消費税金額] = [OUT_店舗伝票外税消費税金額_軽減税率対象] + [OUT_店舗伝票外税消費税金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税対象金額]   = [OUT_店舗伝票内税対象金額_軽減税率対象] + [OUT_店舗伝票内税対象金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_店舗伝票内税消費税金額] = [OUT_店舗伝票内税消費税金額_軽減税率対象] + [OUT_店舗伝票内税消費税金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税対象金額]       = [OUT_伝票外税対象金額_軽減税率対象] + [OUT_伝票外税対象金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_伝票外税消費税金額]     = [OUT_伝票外税消費税金額_軽減税率対象] + [OUT_伝票外税消費税金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税対象金額]       = [OUT_伝票内税対象金額_軽減税率対象] + [OUT_伝票内税対象金額_標準税率対象] '
	SET @strSQL = @strSQL + '      ,[OUT_伝票内税消費税金額]     = [OUT_伝票内税消費税金額_軽減税率対象] + [OUT_伝票内税消費税金額_標準税率対象] '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	SET @strSQL = @strSQL + '   AND [TMP_消費税計算方法区分] <> 1 '
    --SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*--------------------------------------------------------------------------------
	 * ▼旧税率の場合、税率毎項目の値をクリア
	 *--------------------------------------------------------------------------------*/
	SET @strSQL = ''
    SET @strSQL = @strSQL + 'UPDATE ' + @strTargetTableHF
	SET @strSQL = @strSQL + '   SET OUT_店舗伝票外税対象金額_標準税率対象   = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票外税対象金額_軽減税率対象   = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票外税消費税金額_標準税率対象 = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票外税消費税金額_軽減税率対象 = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票内税対象金額_標準税率対象   = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票内税対象金額_軽減税率対象   = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票内税消費税金額_標準税率対象 = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_店舗伝票内税消費税金額_軽減税率対象 = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票外税対象金額_標準税率対象       = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票外税対象金額_軽減税率対象       = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票外税消費税金額_標準税率対象     = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票外税消費税金額_軽減税率対象     = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票内税対象金額_標準税率対象       = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票内税対象金額_軽減税率対象       = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票内税消費税金額_標準税率対象     = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + '     , OUT_伝票内税消費税金額_軽減税率対象     = CASE WHEN [TMP_消費税計算方法区分] = 1 THEN NULL ELSE 0 END '
    SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	SET @strSQL = @strSQL + '   AND [OUT_旧税率フラグ] = 1 '
	--SQL実行
    SET @strParam = ''
	SET @strParam = @strParam + ' @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ',@aspitID nvarchar(60)'
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime=@varCreateDateTime
	, @aspitID=@varAspitId
    SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	
	/*--------------------------------------------------------------------------------
	 * ▼計算結果のチェック
	 *--------------------------------------------------------------------------------*/
	--リトライ判定金額を初期化
	SET @numRtryCheckMoney = Null
	--リトライ判定金額を取得
	SET @strSQL = ''
	SET @strSQL = @strSQL + 'SELECT TOP 1 @denpyoMoney = [OUT_伝票合計金額] '
	SET @strSQL = @strSQL + '  FROM ' + @strTargetTableHF + ' WITH(NOLOCK)'
	SET @strSQL = @strSQL + ' WHERE [作成日時] = @createDateTime '
    SET @strSQL = @strSQL + '   AND [AspitID]  = @aspitId '
	--SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + '  @createDateTime nvarchar(26)'
	SET @strParam = @strParam + ', @aspitID        nvarchar(60)'
	SET @strParam = @strParam + ', @denpyoMoney    numeric(16, 0) OUTPUT'
	EXECUTE sp_executesql @strSQL ,@strParam
	, @createDateTime      = @varCreateDateTime
	, @aspitID             = @varAspitId
	, @denpyoMoney         = @numRtryCheckMoney OUTPUT
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back
	
	--リトライ判定
	IF @numRtryCheckMoney Is Null 
	BEGIN
		--判定金額がNULLの場合はリトライ実施、ただし最大２回まで
		SET @retryCount = @retryCount + 1
		IF @retryCount <= 2 GOTO Retry_Point
	END



	--正常終了
    RETURN 0

/* エラー時処理 */
Error_Back:
	--リトライ判定
	IF @errorCode = 1205
	BEGIN
		--デッドロックの場合はリトライ実施、ただし最大２回まで
		SET @retryCount = @retryCount + 1
		IF @retryCount <= 2 GOTO Retry_Point
	END
	--エラー終了
	IF @errorCode = 1205 RETURN 2003	--デッドロック
	IF @errorCode = -2   RETURN 2002	--タイムアウト
	RETURN 2001							--その他エラー
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
