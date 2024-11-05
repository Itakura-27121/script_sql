IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PS_電子帳簿データ_納品明細書_企業]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
    @createDateTime      VARCHAR(26)     /* 作成日時 */
    ,@subQueryHF         NVARCHAR(255)   /* 対象伝票サブクエリ（伝票HF） */
    ,@subQueryMF         NVARCHAR(255)   /* 対象伝票サブクエリ（伝票MF） */
AS
/************************************************************************
 *  オブジェクト: [PS_電子帳簿データ_納品明細書_企業]
 *  機能概要    : S_電子帳簿データHF_納品明細書_企業・S_電子帳簿データMF_納品明細書_企業の作成
 *  引数        : @createDateTime : 作成日時
 *              : @subQueryHF     : 対象伝票サブクエリ（伝票HF）
 *              : @subQueryMF     : 対象伝票サブクエリ（伝票MF）
 *  戻り値      : 0:成功、1:エラー
 *  備考        : （何かあれば）
 *  更新履歴    : Rev 24.10.28  V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257） by 山下
 ************************************************************************/
BEGIN
    DECLARE @sqlQuery    AS NVARCHAR(MAX)  -- SQL文
    DECLARE @sqlSELECT   AS NVARCHAR(MAX)  -- SELECT句 
    DECLARE @sqlFROM     AS NVARCHAR(MAX)  -- FROM句 
    DECLARE @sqlWHERE    AS NVARCHAR(MAX)  -- WHERE句 
    DECLARE @sqlParmDef  AS NVARCHAR(MAX)  -- SQLパラメータ定義
    DECLARE @intError    AS INT            -- ｴﾗｰｺｰﾄﾞ 
 
    
    --トランザクション
    BEGIN TRANSACTION

    /*------------------------------------------------------------------------*/
    /* 取得対象テーブルのロック                                               */
    /*------------------------------------------------------------------------*/
	-- 伝票HFの行ロック
    EXEC(@subQueryHF)
    SET @intError = @@error 
    IF @intError <> 0 GOTO Error_Proc

	-- 伝票MFの行ロック
    EXEC(@subQueryMF)
    SET @intError = @@error 
    IF @intError <> 0 GOTO Error_Proc


    /*------------------------------------------------------------------------*/
    /* S_電子帳簿データHF_納品明細書_企業を登録                               */
    /*------------------------------------------------------------------------*/
	
	BEGIN
	    -- select句
	    SET @sqlSELECT = 'SELECT ' +
	                     ' 対象伝票サブクエリ.企業CD ' +
						 ',対象伝票サブクエリ.企業伝票番号  ' +
						 ',対象伝票サブクエリ.伝票区分 ' +
						 ',対象伝票サブクエリ.店舗CD ' +
						 ',対象伝票サブクエリ.部門CD ' +
						 ',対象伝票サブクエリ.仕入先CD ' +
						 ',対象伝票サブクエリ.営業所CD ' +
						 ',対象伝票サブクエリ.科目CD ' +
	                     ',対象伝票サブクエリ.発注日 ' +
						 ',対象伝票サブクエリ.仕入日 ' +
						 ',対象伝票サブクエリ.精算仕入日 ' +
						 ',対象伝票サブクエリ.返品元年月 ' +
						 ',対象伝票サブクエリ.消費税率 ' +
						 ',対象伝票サブクエリ.消費税率_軽減 ' +
	                     ',対象伝票サブクエリ.店舗伝票合計金額 ' +
						 ',対象伝票サブクエリ.店舗伝票外税対象金額 ' +
						 ',対象伝票サブクエリ.店舗伝票外税消費税金額 ' +
						 ',対象伝票サブクエリ.伝票合計金額 ' +
						 ',対象伝票サブクエリ.伝票外税対象金額 ' +
						 ',対象伝票サブクエリ.伝票外税消費税金額 ' +
	                     ',1 ' +
						 ',対象伝票サブクエリ.ﾕｰｻﾞID ' +
						 ',  ' +@createDateTime + 
	                     ',対象伝票サブクエリ.MST_企業名 ' +
						 ',対象伝票サブクエリ.MST_店舗名 ' +
						 ',対象伝票サブクエリ.MST_部門名称 ' +
						 ',対象伝票サブクエリ.MST_仕入先名 ' +
						 ',対象伝票サブクエリ.MST_仕入先略称 ' +
						 ',対象伝票サブクエリ.MST_営業所名 ' +
						 ',対象伝票サブクエリ.MST_科目名称 ' +
	                     ',対象伝票サブクエリ.MST_適格請求書発行事業者番号 ' +
						 ',対象伝票サブクエリ.MST_消費税計算方法区分 ' +
						 ',対象伝票サブクエリ.MST_消費税計算区分 ' +
						 ',対象伝票サブクエリ.MST_適格請求書_確認メッセージ ' +
	                     ',対象伝票サブクエリ.MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ ' +
						 ',対象伝票サブクエリ.MST_FCｵｰﾅｰ企業CD ' +
						 ',対象伝票サブクエリ.MST_FCｵｰﾅｰ企業名' 

	    -- from句
    	SET @sqlFROM = 'FROM ( ' +@subQueryHF  + ') AS 対象伝票サブクエリ' 

	    -- where句
    	SET @sqlWHERE = 'WHERE NOT EXISTS ( ' +
		                    'SELECT *  ' +
						    'FROM S_電子帳簿データHF_納品明細書_企業 AS 電子帳簿HF ' +
						    'WHERE 電子帳簿HF.企業CD = 対象伝票サブクエリ.企業CD ' +
						    'AND 電子帳簿HF.企業伝票番号 = 対象伝票サブクエリ.伝票番号 ' +
						')' 


	    SET @sqlQuery = 'INSERT INTO S_電子帳簿データHF_納品明細書_企業' 
	    SET @sqlQuery = @sqlQuery + @sqlSELECT + @sqlFROM + @sqlWHERE 

        SET @intError = 0

        SET @sqlParmDef = N'@CreateDateTime varchar(26)'
        SET @sqlParmDef = @sqlParmDef + N', @subQueryHF NVARCHAR(255)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @CreateDateTime, @subQueryHF
        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

	END

    /*------------------------------------------------------------------------*/
    /* S_電子帳簿データMF_納品明細書_企業を登録                               */
    /*------------------------------------------------------------------------*/


    IF @@error <> 0
	    GOTO Error_Proc
	ELSE
	    --コミット
	    COMMIT TRANSACTION

    RETURN 0

END

/* エラー時処理 */
Error_Proc:
    --ロールバック
    ROLLBACK TRANSACTION
	RETURN 1

GO
