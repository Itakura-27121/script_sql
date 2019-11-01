SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 

DROP PROCEDURE PH_発注状況照会

GO


--☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆
--   関数名	  : PH_発注状況照会
--   機能概要 : 発注状況照会(GHF050)の表示
--   引数     : @SessionID  varchar(20)  (IN):セッションID（識別用）
--              @SakuseiYMD varchar(19)  (IN):作成日時（識別用）
--              @Hattyubi   varchar(10)  (IN):発注日
--              @Where      varchar(225) (IN):WHERE文字列
--   戻り値   : 0；成功 1；失敗
--   備考     :
--   更新履歴 : 2001/02/19  Ver001	by 林田
--            : 2001/03/22  Ver002	by 林田 SessionID,作成日時追加
--                                          食材ごとに更新していたのを店舗CDごとに変更
--            : 2001/03/23  Ver003	by 林田 ファイル抽出をプログラム側で行う
--            : 2001/11/26  Revision 1.1.0	by 山村 納品日でも検索できるように変更
--            : 2002/02/12  Revision 1.2.0	by 藤田 発注数量=0は発注件数に加算しない
--            : 2002/05/24  Revision 1.2.1	by 山村 同一納品日で複数発注日が正しく表示されないバグ修正
--            : Rev 12.8.16 イートアンドバックアップセンター対応 by 田坂
--            : Rev 12.8.31 レスポンス改善の為、当ストアドは廃止 by 田坂
--☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆

CREATE PROCEDURE PH_発注状況照会

	@SessionID   varchar(20)    /* セッションID */
	,@SakuseiYMD varchar(19)    /* 作成日時 */
	,@Hattyubi   varchar(10)    /* 発注日 */
	,@Where      varchar(225)   /* WHERE文 */
	,@DateKbn    int			/* 日付指定区分 */

AS

SET NOCOUNT ON					/* コメントを表示させない */

/*------------------*/
/*       定義       	     */
/*------------------*/

DECLARE @varHattyubi		varchar(10)     /* 発注日 */
DECLARE @intKigyoCD		    numeric(8,0)    /* 企業コード */
DECLARE @intTikuCD		    numeric(4,0)    /* 地区コード */
DECLARE @strTikuMei		    varchar(20)     /* 地区名 */
DECLARE @intTenpoCD		    numeric(4,0)    /* 店舗コード */
DECLARE @strTenpoMei		varchar(50)		/* 店舗名 */
DECLARE @strKakutei	        varchar(19)		/* 確定日時 */
DECLARE @strKousin	        varchar(19)		/* 更新日付 */
DECLARE @intCount 	        numeric(4,0)	/* カウント */
DECLARE @intHattyuKingaku  	numeric(10,0)   /* 発注金額 */
DECLARE @strNouhinbi 	    varchar(10)     /* 納品日 */
DECLARE @varNouhinbi	    varchar(10)		/* 納品日 */
DECLARE @strKakuteiHattyu 	varchar(10)		/* 発注日 */

DECLARE @agstrQuery         nvarchar(4000)	/* SQL文字列 */

SET @varHattyubi=CONVERT(varchar,@Hattyubi)	

/*********************/
/*       処理      	       */
/*********************/

/*----------------------------*/
/*	ワークファイルを削除する	   */
/*----------------------------*/

/*BEGIN TRANSACTION*/	/* トランザクション */
/*	DELETE  WH_発注状況照会
	
	WHERE 

		((WH_発注状況照会.企業CD=@KigyoCD) AND 
		(WH_発注状況照会.ﾕｰｻﾞID=@UserID)) 

IF @@error <> 0 GOTO Error_RollBack*/

/*       コミット                         */
/*COMMIT TRANSACTION*/		
	
/*----------------------------*/
/*	マスタデータを抽出する	   */
/*----------------------------*/

	SET  @agstrQuery ='

	SELECT 
	
		M_企業.企業CD, 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称

	FROM 

		M_店舗

		LEFT JOIN M_地区 ON 
			M_店舗.地区CD = M_地区.地区CD AND 
			M_店舗.企業CD = M_地区.企業CD 
		
		LEFT JOIN M_企業 ON
			M_地区.企業CD = M_企業.企業CD
	
	
	WHERE ' + @Where+ '

	GROUP BY 
        M_企業.企業CD, 
	    M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称'

/*	カーソル宣言andSQL実行	   */
	exec('DECLARE main_cursor CURSOR FOR ' + @agstrQuery)

/*-----------------------*/
/*	カーソルオープン	   */
/*--------------------- -*/

OPEN main_cursor

FETCH NEXT FROM main_cursor

INTO  
@intKigyoCD,
@intTikuCD,
@strTikuMei,
@intTenpoCD,
@strTenpoMei

BEGIN TRANSACTION	/* トランザクション */

/*	カーソルステータスが0になるまで	   */
WHILE @@FETCH_STATUS=0

BEGIN
	
	/* H_発注確定管理F存在ﾁｪｯｸ(確定日時抽出) */
	SET @strKakutei = NULL		    /* 確定日時 */
	SET @strKakuteiHattyu = NULL    /* 発注日 */

/*変更 Rev 1.1.0 2001/11/26 ---s */
    IF @DateKbn = 0
        --発注日指定(確定分のみ)の場合
        BEGIN
            SELECT 
                @strKakutei = RIGHT(確定日時,8),
                @strKakuteiHattyu = 発注日
            FROM 
                H_発注確定管理F
            WHERE 
                企業CD = @intKigyoCD AND
                店舗CD=@intTenpoCD AND
                発注日=@varHattyubi 
            
            
            /* H_発注F存在ﾁｪｯｸ(更新日付の最大・IDのカウント・発注金額の合計・納品日抽出) */
            SET @strKousin = NULL		/* 更新日付 */
            SET @intCount = 0			/* カウント */
            SET @intHattyuKingaku = 0	/* 発注金額 */	
            SET @strNouhinbi = NULL		/* 納品日 */

            SELECT 
                @strKousin         = MAX(更新日付)
                ,@intCount         = COUNT(ID)
                ,@intHattyuKingaku = SUM(発注金額)
                ,@strNouhinbi      = MAX(納品日)
            FROM 
                H_発注F
            WHERE 
                企業CD = @intKigyoCD
                AND 店舗CD = @intTenpoCD
                AND 発注日 = @varHattyubi
                AND 発注締ﾌﾗｸﾞ = 1

            GROUP BY
                企業CD,
                店舗CD,
                発注日
        END
    ELSE IF @DateKbn = 1
        --納品日指定(未確定分含む)の場合
        BEGIN
            
            /* H_発注F存在ﾁｪｯｸ(更新日付の最大・IDのカウント・発注金額の合計・納品日抽出) */
            SET @strKousin = NULL		/* 更新日付 */
            SET @intCount = 0			/* カウント */
            SET @intHattyuKingaku = 0	/* 発注金額 */	
            SET @strNouhinbi = NULL		/* 納品日 */

            SELECT
                @strKousin          = MAX(更新日付)
                , @intCount         = COUNT(ID)
                , @intHattyuKingaku = SUM(発注金額)
                , @strNouhinbi      = MAX(納品日) 
            FROM
                ( 
                    SELECT
                          ID
                        , 納品日
                        , 発注金額
                        , 更新日付 
                    FROM
                        H_発注F 
                    WHERE
                        企業CD = @intKigyoCD
                        AND 店舗CD = @intTenpoCD
                        AND 発注数量 <> 0 
                        AND 納品日 = @varHattyubi
                    UNION ALL 
                    SELECT
                          ID
                        , 納品日
                        , 発注予定金額
                        , 更新日付 
                    FROM
                        H_発注予定F 
                    WHERE
                        企業CD = @intKigyoCD
                        AND 店舗CD = @intTenpoCD
                        AND 発注予定数量 <> 0 
                        AND 納品日 = @varHattyubi
                        AND 発注日 = ''
                ) TEMP_TABLE
        END
    ELSE
        --指定無し(発注締前のみ)の場合
        BEGIN
            
            /* H_発注F存在ﾁｪｯｸ(更新日付の最大・IDのカウント・発注金額の合計・納品日抽出) */
            SET @strKousin = NULL		/* 更新日付 */
            SET @intCount = 0			/* カウント */
            SET @intHattyuKingaku = 0	/* 発注金額 */	
            SET @strNouhinbi = NULL		/* 納品日 */

            SELECT
                @strKousin          = MAX(更新日付)
                , @intCount         = COUNT(ID)
                , @intHattyuKingaku = SUM(発注金額)
                , @strNouhinbi      = MAX(納品日) 
            FROM
                ( 
                    SELECT
                          ID
                        , 納品日
                        , 発注金額
                        , 更新日付 
                    FROM
                        H_発注F 
                    WHERE
                        企業CD = @intKigyoCD
                        AND 店舗CD = @intTenpoCD
                        AND 発注数量 <> 0 
                        AND 発注締ﾌﾗｸﾞ = 0
                    UNION ALL 
                    SELECT
                          ID
                        , 納品日
                        , 発注予定金額
                        , 更新日付 
                    FROM
                        H_発注予定F 
                    WHERE
                        企業CD = @intKigyoCD
                        AND 店舗CD = @intTenpoCD
                        AND 発注予定数量 <> 0 
                        AND 発注日 = ''
                ) TEMP_TABLE
        END
/*変更 Rev 1.1.0 2001/11/26 ---e */

	SET @varNouhinbi=CONVERT(varchar,@strNouhinbi)	
	
	/*----------------------------------------------------*/
	/*	メイン抽出条件、ワークファイルWH_発注状況照会を作成する      */
	/*----------------------------------------------------*/
	
	INSERT INTO WH_発注状況照会

		(店舗CD,
		 SESSIONID,
		 作成日時,
		 地区CD,
		 地区名,
		 店舗名,
		 発注状況,
		 最終発注時間,
		 発注件数,
		 発注金額)

	SELECT DISTINCT

		 @intTenpoCD, 	/* 店舗コード */
		 @SessionID,	/* セッションID */
		 @SakuseiYMD,	/* 作成日時 */
		 @intTikuCD,	/* 地区コード */
		 @strTikuMei,	/* 地区名 */
	     @strTenpoMei,  /* 店舗名 */
			
	/* 発注状況 */
	
		CASE 	
			WHEN @intCount = 0 AND 
				 @strKakuteiHattyu IS NULL THEN '×'
			ELSE '○'
		END,
	
	/* 最終発注時間 */				
	
	 	CASE 	
			WHEN @intCount <> 0 THEN @strKousin
			WHEN @intCount = 0 AND
				 @strKakuteiHattyu IS NOT NULL THEN @strKakutei
			ELSE  NULL
		END,
	
	/* 発注件数 */					
	
	 	CASE 	
			WHEN @intCount <> 0 THEN @intCount
			WHEN @intCount = 0 AND
				 @strKakuteiHattyu IS NOT NULL THEN 0
			ELSE  NULL
		END,
	
	/* 発注金額 */					
	
		@intHattyuKingaku
	
	FROM 

		M_店舗
	
	WHERE 

		((M_店舗.企業CD=@intKigyoCD) AND 
		(M_店舗.店舗CD=@intTenpoCD) AND 
		(M_店舗.地区CD=@intTikuCD))
	
	GROUP BY
		
		M_店舗.企業CD, 
		M_店舗.店舗CD, 
		M_店舗.地区CD


	IF @@error <> 0 GOTO Error_RollBack
	
	/*-----------------------*/
	/*	次のレコードへ	   */
	/*--------------------- -*/
	
	FETCH NEXT FROM main_cursor
	INTO  
	@intKigyoCD,
	@intTikuCD,	
	@strTikuMei,	
	@intTenpoCD,
	@strTenpoMei

END

/*-----------------------*/
/*	カーソルクローズ	   */
/*--------------------- -*/

CLOSE main_cursor

DEALLOCATE main_cursor

/*       コミット                         */
COMMIT TRANSACTION		

/*----------------------------*/
/*	ワークテーブルから値をゲット	   */
/*----------------------------*/

-- exec aaa

/*	SELECT

		地区CD,
		地区名,
		店舗CD,
		店舗名,
		MAX(発注状況) aaa,
		MAX(最終発注時間) bbb,
		SUM(発注件数) ccc,
		SUM(発注金額) ddd

	FROM WH_発注状況照会

	WHERE
		 ((WH_発注状況照会.SESSIONID = @SessionID) AND
		 (WH_発注状況照会.作成日時    = @SakuseiYMD))

	GROUP BY

 		SESSIONID,
		作成日時,
		店舗CD,
		店舗名,
		地区CD,
		地区名		
*/

/*       戻り値正常化             */
RETURN 0



/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1



















GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

