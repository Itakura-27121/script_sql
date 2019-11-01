if exists (select * from dbo.sysobjects where id = object_id(N'[PG_前月棚卸数取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_前月棚卸数取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_前月棚卸数取得
	@intKigyoCd		int		/* 企業CD */
	,@intTenpoCd		int		/* 店舗CD */
	,@intBumonCd		int		/* 部門CD */
	,@vcrSyokuzaiCd		varchar(13)	/* 企業食材CD */
	,@vcrTaisyoYM		varchar(10)	/* 対象年月 */	
	,@intTankaKbn		int		/* 単価区分 */
	,@vcrShimeYM_Last	varchar(10)	/* 締年月 */
	,@intMZaikoFlg		int		/* 在庫締ﾌﾗｸﾞ */
	,@intKensakuJoken	int		/* 検索条件 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_前月棚卸数取得
//  版数　　: 001
//  機能概要: 前月の棚卸データを取得
//  引数　　: @intKigyoCd	int			企業CD
//  　　　　: @intTenpoCd	int			店舗CD
//  　　　　: @intBumonCd	int			部門CD
//  　　　　: @vcrSyokuzaiCd	varchar(13)		企業食材CD
//  　　　　: @vcrTaisyoYM	varchar(10)		対象年月 	
//  　　　　: @intTankaKbn	int			単価区分 
//  　　　　: @vcrShimeYM_Last	varchar(10)		締年月 
//  　　　　: @intMZaikoFlg	int			在庫締ﾌﾗｸﾞ 
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/01/23    Rev 1.0.0 by 中本
//  更新履歴: Rev 13.8.24 アイビー対応 by 土井
//  更新履歴: Rev 14.5.19 バグ修正 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

DECLARE @vcrTankaNm		varchar(20)	/* 単価名 */
DECLARE @vcrTankaNm_Tana	varchar(20)	/* 単価名 */
DECLARE @vcrSQL			varchar(2000)	/* SQL */
DECLARE @vcrSQL_Where		varchar(1000)	/* Where */
DECLARE @vcrTblNm		varchar(20)	/* 対象ﾃｰﾌﾞﾙ名 */

/*------------------*/
/*       処理       */
/*------------------*/

	IF @intTankaKbn = 0 	/* 単価計算区分 */
	BEGIN
		SET @vcrTankaNm = '末最終仕入出庫単価'
		SET @vcrTankaNm_Tana = '末最終仕入単価'
	END
	ELSE
	BEGIN
		SET @vcrTankaNm = '末月別総平均単価'
		SET @vcrTankaNm_Tana = '末月別総平均単価'
	END

	/*-----WHERE句----------------------------------------------------------------------------------------*/
	/* 企業食材CD */
	SET @vcrSQL_Where = ' Where 企業食材CD=' + '''' + @vcrSyokuzaiCd + ''''

	/* 企業CD  */	
	SET @vcrSQL_Where = @vcrSQL_Where + ' AND 企業CD=' + CONVERT(varchar,@intKigyoCd)

	/* 店舗CD  */
	SET @vcrSQL_Where = @vcrSQL_Where + ' AND 店舗CD=' + CONVERT(varchar,@intTenpoCd)

	/* 部門CD  */
	SET @vcrSQL_Where = @vcrSQL_Where + ' AND 部門CD=' + CONVERT(varchar,@intBumonCd)

	/*-----SQL----------------------------------------------------------------------------------------*/
	/* 在庫の前月残を抽出 */
	IF @vcrShimeYM_Last>=@vcrTaisyoYM AND @intMZaikoFlg = 0 /* 締処理済みか？ */
	BEGIN
		SET @vcrTblNm = 'G_在庫履歴F'
		SET @vcrSQL = 'SELECT ' +  
					  'SUM(前月末棚卸数) as 前月末棚卸数' + 
					  ',SUM((前月' + @vcrTankaNm_Tana + ')*(前月末棚卸数)) as 前月末棚卸金額' + 
					  ',SUM((当月' + @vcrTankaNm_Tana + ')*(当月末棚卸数)) as 当月末棚卸金額' + 
					  ' FROM ' + @vcrTblNm + 
					  @vcrSQL_Where + 
					  ' AND 年月=' + '''' + @vcrTaisyoYM + '''' 
	END
	ELSE
	BEGIN 
		SET @vcrTblNm = 'G_在庫F'
		IF @intMZaikoFlg = 1 
		BEGIN
			SET @vcrSQL = 'SELECT SUM(aaa.前月末棚卸数),SUM(aaa.前月末棚卸金額),SUM(aaa.当月末棚卸金額) FROM (' + 
						  'SELECT SUM(前月末棚卸数) as 前月末棚卸数' + 
						  ',SUM((前月' + @vcrTankaNm_Tana + ')*(前月末棚卸数)) as 前月末棚卸金額' + 
						  ',SUM((当月末最終仕入単価)*' + 
						  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数)) as 当月末棚卸金額' + 
						  ' FROM ' + @vcrTblNm +  
						  @vcrSQL_Where + 
						  ' AND 年月=' + '''' + @vcrTaisyoYM + '''' + 
						  ' UNION ' + 
						  'SELECT ' + 
						  'SUM(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数) as 前月末棚卸数' + 
						  ',SUM((当月末最終仕入単価)*' + 
						  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' +
						  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数)) as 前月末棚卸金額' + 
						  ',SUM((翌月末最終仕入単価)*' + 
						  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数' + 
						  '+翌月仕入入庫数+翌月本部移動入庫数+翌月移動入庫数' + 
						  '+ISNULL(翌月生産入庫数,0)-ISNULL(翌月生産出庫数,0)' + --Rev 13.8.24 add
						  '-翌月移動出庫数-翌月売上出庫数-翌月入力出庫数-翌月ﾒﾆｭｰ廃棄数-翌月食材廃棄数-翌月棚卸出庫数)) as 当月末棚卸金額' + 
						  ' FROM ' + @vcrTblNm +  
						  @vcrSQL_Where + 
						  ' AND 年月=' + '''' + REPLACE(CONVERT(varchar(7),DATEADD(m,-1,@vcrTaisyoYM + '/01'),120),'-','/') + '''' + 
						  ') as aaa'		
		END	
		ELSE
		BEGIN
			IF @vcrTaisyoYM <= REPLACE(CONVERT(varchar(7),DATEADD(m,1,@vcrShimeYM_Last + '/01'),120),'-','/')
				SET @vcrSQL = 'SELECT ' + 
						  	  'SUM(前月末棚卸数) as 前月末棚卸数' + 
						  	  ',SUM((前月' + @vcrTankaNm_Tana + ')*(前月末棚卸数)) as 前月末棚卸金額' + 
					      	  ',SUM((当月末最終仕入単価)*' + 
						  	  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  	  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  	  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数)) as 当月末棚卸金額' + 
						  	  ' FROM ' + @vcrTblNm + 
						  	  @vcrSQL_Where + 
						  	  ' AND 年月=' + '''' + @vcrTaisyoYM + ''''
			ELSE
				SET @vcrSQL = 'SELECT ' +
						  	  'SUM(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  	  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  	  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数)  as 前月末棚卸数' + 
						  	  ',SUM((当月末最終仕入単価)*' + 
							  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数' + 
						  	  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  	  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数))  as 前月末棚卸金額' + 
						  	  ',SUM((翌月末最終仕入単価)*' + 
						  	  '(前月末棚卸数+当月仕入入庫数+当月本部移動入庫数+当月移動入庫数-' + 
						  	  '+ISNULL(当月生産入庫数,0)-ISNULL(当月生産出庫数,0)' + --Rev 13.8.24 add
						  	  '-当月移動出庫数-当月売上出庫数-当月入力出庫数-当月ﾒﾆｭｰ廃棄数-当月食材廃棄数-当月棚卸出庫数+' + 
						  	  '翌月仕入入庫数+翌月本部移動入庫数+翌月移動入庫数-' + 
						  	  '+ISNULL(翌月生産入庫数,0)-ISNULL(翌月生産出庫数,0)' + --Rev 13.8.24 add
						  	  '-翌月移動出庫数-翌月売上出庫数-翌月入力出庫数-翌月ﾒﾆｭｰ廃棄数-翌月食材廃棄数-翌月棚卸出庫数))  as 当月末棚卸金額' + 
						  	  ' FROM ' + @vcrTblNm +  
						  	  @vcrSQL_Where + 
						  	  ' AND 年月=' + '''' + REPLACE(CONVERT(varchar(7),DATEADD(m,-1,@vcrTaisyoYM + '/01'),120),'-','/') + ''''
		END	
	END

	EXECUTE(@vcrSQL) 

    IF @@error <> 0
        RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

