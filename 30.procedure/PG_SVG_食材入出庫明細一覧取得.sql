if exists (select * from dbo.sysobjects where id = object_id(N'[PG_SVG_食材入出庫明細一覧取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_SVG_食材入出庫明細一覧取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE PG_SVG_食材入出庫明細一覧取得
     @intKigyoCd 		int
    ,@intTenpoCd 		int
    ,@vcrBumonCd 		varchar(8)		/* 部門CD（NOSELECT含） */
    ,@vcrSyokuzaiCd 	varchar(13)
    ,@vcrDateFrom 		varchar(10)
    ,@vcrDateTo 		varchar(10)
    ,@vcrTaisyoYM		varchar(7)
	,@intTankaKbn		int
	,@vcrShimeYM_Last	varchar(7)
	,@intMZaikoFlg		int
	,@intKensakuJoken	int
    ,@vcrSessionID 		varchar(20)      /* ｾｯｼｮﾝID */
    ,@vcrSysDate 		varchar(19)      /* 作成日時 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : PG_SVG_食材入出庫明細一覧取得
//  版数　　 : 001
//  機能概要 : 前回棚卸までの棚卸出庫数を取得
//  引数　　 : @intKigyoCd 		int          :企業CD    
//  　　　　 : @intTenpoCd 		int          :店舗CD 
//  　　　　 : @vcrSyokuzaiCd 	varchar(13)  :食材CD
//  　　　　 : @vcrDateFrom 	varchar(10)  :指定日(From)…対象日From
//  　　　　 : @vcrDateTo 		varchar(10)  :指定日(To)…棚卸日
//  戻り値　 : 棚卸日 			varchar(10)
//  　　　　 : 棚卸出庫数 		money
//  備考　　 :
//  更新履歴 : 2002/04/01 Rev 1.0.0 by 中本
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
    DECLARE @vcrNengappi 			varchar(10)    	/* 年月日 */
	DECLARE @vcrNengappi_WK 		varchar(10)    	/* 年月日 */
    DECLARE @mnyTanaoroshiSu 		money     		/* 棚卸数 */
    DECLARE @mnyTanaoroshiSu_WK 	money     		/* 棚卸数 */
    DECLARE @mnyTanaoroshiKin 		money     		/* 棚卸金額 */
    DECLARE @mnyTanaoroshiKin_WK 	money     		/* 棚卸金額 */
	DECLARE @intBumonCd 			int       	 	/* 部門CD */
	DECLARE @intBumonCd_WK      	int 			/* 部門CD */
	DECLARE @intRetValue 			int             /* 戻り値 */
    DECLARE @mnyNextTanaoroshiKin_WK 	money     	/* 棚卸金額 */
	DECLARE @vcrSQL					varchar(2000)	/* SQL */

	/* 一時ファイル作成 */
	CREATE TABLE #棚卸出庫(
		 棚卸日			varchar(10)
		,部門CD			int
	    ,棚卸出庫数 	money
	    ,棚卸出庫金額 	money
	)

	/* 一時ファイル作成 */
	CREATE TABLE #前月棚卸(
	     前月末棚卸数 money
	    ,前月末棚卸金額 money
	    ,当月末棚卸金額 money
	)

	SET @vcrSQL = 'DECLARE csrTanaoroshi CURSOR FOR ' + 
        		  'SELECT ' +  
			 	  '部門CD,年月日,棚卸数,棚卸金額 ' + 
        		  'FROM G_棚卸F ' + 
        		  'WHERE ' + 
            	  '企業CD = ' + CONVERT(varchar,@intKigyoCd) +  
             	  ' AND 店舗CD = ' + CONVERT(varchar,@intTenpoCd) 
	IF @intKensakuJoken = 1 AND @vcrBumonCd <> 'NOSELECT'
		SET @vcrSQL = @vcrSQL + ' AND 部門CD = ' + @vcrBumonCd   
  
    SET @vcrSQL = @vcrSQL + ' AND 企業食材CD = ' + '''' + @vcrSyokuzaiCd + '''' +  
                  ' AND 年月日 >= ' + '''' + @vcrDateFrom + '''' +   
            	  ' AND 年月日 <= ' + '''' + @vcrDateTo + '''' + 
				  ' ORDER BY 部門CD,年月日'

	EXECUTE(@vcrSQL) 

    IF @@error <> 0
        RETURN @@error

    /* カーソルを開く */
	OPEN csrTanaoroshi
    
    /* レコードデータの読込 */
    FETCH NEXT FROM csrTanaoroshi INTO
        @intBumonCd,@vcrNengappi,@mnyTanaoroshiSu,@mnyTanaoroshiKin

	SET @intBumonCd_WK = 9999
	SET @vcrNengappi_WK = '0000/00/00'

    /* 件数分繰り返す */
    WHILE @@FETCH_STATUS <> -1
    BEGIN

		IF @intBumonCd_WK <> @intBumonCd
		BEGIN
			SET @vcrNengappi_WK = @vcrDateFrom
			SET @intBumonCd_WK = @intBumonCd

	    	SET @mnyTanaoroshiSu_WK = 0
	    	SET	@mnyTanaoroshiKin_WK = 0
	    	SET	@mnyNextTanaoroshiKin_WK = 0

			DELETE FROM #前月棚卸
			IF @intRetValue <> 0
			    RETURN -1

		    /* 前月末棚卸数・前月末棚卸金額取得 */
			INSERT INTO #前月棚卸
			EXEC @intRetValue = PG_前月棚卸数取得 @intKigyoCd,@intTenpoCd,@intBumonCd,@vcrSyokuzaiCd
			    ,@vcrTaisyoYM,@intTankaKbn,@vcrShimeYM_Last,@intMZaikoFlg,@intKensakuJoken

			IF @intRetValue <> 0
			    RETURN -1

			SELECT 
	    		@mnyTanaoroshiSu_WK = 前月末棚卸数
	           ,@mnyTanaoroshiKin_WK = 前月末棚卸金額
	    	   ,@mnyNextTanaoroshiKin_WK = 当月末棚卸金額
			FROM
				#前月棚卸
		END	

        INSERT INTO #棚卸出庫(
			 棚卸日
			,部門CD
		    ,棚卸出庫数
		    ,棚卸出庫金額
        )SELECT
             @vcrNengappi
			,@intBumonCd
            ,@mnyTanaoroshiSu_WK + 在庫変動.変動数量 - @mnyTanaoroshiSu
            ,@mnyTanaoroshiKin_WK + 在庫変動.変動金額 - @mnyTanaoroshiKin
        FROM (
            SELECT
                企業食材CD,前月末棚卸数
            FROM
                G_在庫F
            WHERE
                企業CD = @intKigyoCd 
                AND 店舗CD = @intTenpoCd 
                AND 部門CD = @intBumonCd
                AND 企業食材CD = @vcrSyokuzaiCd
            ) AS G_在庫F
            INNER JOIN
            dbo.fn_GetZaikoHendou(@intKigyoCd,@intTenpoCd,@intBumonCd
                ,@vcrNengappi_WK,@vcrNengappi,@vcrSyokuzaiCd) AS 在庫変動
            ON G_在庫F.企業食材CD = 在庫変動.企業食材CD

	    IF @@error <> 0
	        RETURN @@error

		SET @vcrNengappi_WK = REPLACE(CONVERT(varchar(10),DATEADD(dd,1,@vcrNengappi),120),'-','/')
        SET @mnyTanaoroshiSu_WK = @mnyTanaoroshiSu
        SET @mnyTanaoroshiKin_WK = @mnyTanaoroshiKin

        /* レコードデータの読込 */
        FETCH NEXT FROM csrTanaoroshi INTO
	        @intBumonCd,@vcrNengappi,@mnyTanaoroshiSu,@mnyTanaoroshiKin
    END
    
    /* カーソルを閉じる */
    Close csrTanaoroshi
    
    /* カーソルを削除 */
    DEALLOCATE csrTanaoroshi

    INSERT INTO SVG_食材入出庫明細一覧(
		SESSIONID
	   ,作成日時
	   ,企業CD
	   ,店舗CD
	   ,部門CD
	   ,企業食材CD
	   ,棚卸日
	   ,棚卸出庫数
	   ,棚卸出庫金額
    )SELECT
    	@vcrSessionID
       ,@vcrSysDate
	   ,@intKigyoCd
	   ,@intTenpoCd
	   ,部門CD
	   ,@vcrSyokuzaiCd
	   ,棚卸日
	   ,棚卸出庫数
	   ,棚卸出庫金額
	FROM
		#棚卸出庫

    IF @@error <> 0
        RETURN @@error

	/* 一時ファイル削除 */
	DELETE FROM #棚卸出庫

    IF @@error <> 0
        RETURN @@error

    RETURN 0

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


