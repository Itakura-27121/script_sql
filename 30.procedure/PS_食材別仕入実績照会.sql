if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_食材別仕入実績照会]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_食材別仕入実績照会]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE        PROCEDURE PS_食材別仕入実績照会
		@KigyoCd numeric(8,0),		/* 企業CD */
		@SessionID varchar(20),		/* SESSIONID */
		@SystemDate varchar(19),		/* システム日付 */
		@SelectTani numeric(1,0),		/* 出力単位 【地区：0  業態：1】 */
                    @ShiireFrom varchar(10),		/* 仕入日From */
		@ShiireTo varchar(10),		/* 仕入日To */
		@SelectTenpoData varchar(5000),	/* 選択店舗CD */
		@TenpoDataCnt numeric(3,0),	/* 選択店舗データ件数 */
		@SelectData varchar(5000),		/* 選択大分類CD */
		@DataCnt numeric(3,0)		/* 選択大分類データ件数 */

AS


SET NoCount ON


/********************/
/*            定義             */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd numeric(8,0)		/* ファイル存在チェック用CD */
DECLARE @intIdx1 int				/* ループカウンタ１ */
DECLARE @intIdx2 int				/* ループカウンタ２ */
DECLARE @intStart1 int				/* 開始文字位置１ */
DECLARE @intStart2 int				/* 開始文字位置２ */
	
/* エラーコード */
DECLARE @intError int				

/* 抽出店舗CD */
DECLARE @intSelectTenpo int	

/* 抽出大分類CD */
DECLARE @intSelectDaibunrui int		


/********************/
/*            処理             */
/********************/


/* トランザクション */
BEGIN TRANSACTION	


/*----------------------------------------*/
/* ループカウンタ１・開始文字位置１にデータをセットする */
/*----------------------------------------*/
SET @intIdx1 = 1
SET @intStart1 = 1


/*-------------------------------------*/
/* ループカウンタ１ <= 店舗データ件数の間繰り返す */
/*-------------------------------------*/
WHILE @intIdx1 <= @TenpoDataCnt
BEGIN
	
	/* 店舗CDのデータを取得 */
	SET @intSelectTenpo=NULL
	SET @intSelectTenpo=CONVERT(int,SUBSTRING(@SelectTenpoData,@intStart1,4))	
	


	/*----------------------------------------*/
	/* ループカウンタ２・開始文字位置２にデータをセットする */
	/*----------------------------------------*/
	SET @intIdx2 = 1
	SET @intStart2 = 1
	
	
	/*---------------------------------------*/
	/* ループカウンタ２ <= 大分類データ件数の間繰り返す */
	/*---------------------------------------*/
	WHILE @intIdx2 <= @DataCnt
	BEGIN
		
		SET @intSelectDaibunrui=NULL
		SET @intSelectDaibunrui=CONVERT(int,SUBSTRING(@SelectData,@intStart2,8))	
		
		
		/*------------------------*/
		/* S_仕入日次実績F存在チェック */
		/*------------------------*/
		SET @numChkCd=0

		SELECT
			@numChkCd=S_仕入日次実績F.企業CD
		FROM
			S_仕入日次実績F
			INNER JOIN M_店舗
				ON S_仕入日次実績F.企業CD = M_店舗.企業CD AND S_仕入日次実績F.店舗CD = M_店舗.店舗CD
			INNER JOIN M_地区
				ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD
			INNER JOIN M_業態
				ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD
			INNER JOIN 									
				(M_企業食材 LEFT  JOIN M_大分類
				ON M_企業食材.企業CD = M_大分類.企業CD AND M_企業食材.大分類CD = M_大分類.大分類CD)
				ON S_仕入日次実績F.企業CD = M_企業食材.企業CD AND S_仕入日次実績F.企業食材CD = M_企業食材.企業食材CD
		WHERE 
		          S_仕入日次実績F.企業CD=@KigyoCd
		AND    S_仕入日次実績F.店舗CD=@intSelectTenpo
		AND    M_企業食材.大分類CD=@intSelectDaibunrui
		AND 	S_仕入日次実績F.仕入日>=@ShiireFrom
		AND 	S_仕入日次実績F.仕入日<=@ShiireTo

		
		
		/*---------------------------------------------------------------------*/
		/* 				★★WS_食材別仕入高にデータ追加★★ 			     */
		/* →データが存在しない場合は次のIF文を通らず、ループカウンタ２・開始文字位置２を加算する */
		/*---------------------------------------------------------------------*/
		IF @numChkCd<>0

			BEGIN

			/* エラーコードをセット */
			SET @intError=99
	
			INSERT INTO
				WS_食材別仕入高 (
				WS_食材別仕入高.企業CD,
				WS_食材別仕入高.SESSIONID,
				WS_食材別仕入高.作成日時,
				WS_食材別仕入高.地区CD,
				WS_食材別仕入高.地区名,
				WS_食材別仕入高.店舗CD,
				WS_食材別仕入高.店舗名,
				WS_食材別仕入高.大分類CD,
				WS_食材別仕入高.大分類名,
				WS_食材別仕入高.中分類CD,
				WS_食材別仕入高.食材CD,
				WS_食材別仕入高.食材名,
				WS_食材別仕入高.仕入数量,
				WS_食材別仕入高.合計金額 )
			SELECT
				@KigyoCd, 	
				@SessionID, 
				@SystemDate,
				CASE @SelectTani WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,
				CASE @SelectTani WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,
				S_仕入日次実績F.店舗CD,
				M_店舗.店舗名称,
				M_企業食材.大分類CD,
				M_大分類.大分類名称,
				M_企業食材.中分類CD,
				S_仕入日次実績F.企業食材CD,
				M_企業食材.企業食材名称,
				SUM(S_仕入日次実績F.仕入実績数量),
				SUM(S_仕入日次実績F.仕入実績金額)
			FROM
				S_仕入日次実績F
				INNER JOIN M_店舗
					ON S_仕入日次実績F.企業CD = M_店舗.企業CD AND S_仕入日次実績F.店舗CD = M_店舗.店舗CD
				INNER JOIN M_地区
					ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD
				INNER JOIN M_業態
					ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD
				INNER JOIN 									
					(M_企業食材 LEFT  JOIN M_大分類
					ON M_企業食材.企業CD = M_大分類.企業CD AND M_企業食材.大分類CD = M_大分類.大分類CD)
					ON S_仕入日次実績F.企業CD = M_企業食材.企業CD AND S_仕入日次実績F.企業食材CD = M_企業食材.企業食材CD

			WHERE 
			          S_仕入日次実績F.企業CD=@KigyoCd
			AND    S_仕入日次実績F.店舗CD=@intSelectTenpo
			AND    M_企業食材.大分類CD=@intSelectDaibunrui
			AND 	S_仕入日次実績F.仕入日>=@ShiireFrom
			AND 	S_仕入日次実績F.仕入日<=@ShiireTo
			GROUP BY 
				S_仕入日次実績F.企業CD,
				CASE @SelectTani WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,
				CASE @SelectTani WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,
				S_仕入日次実績F.店舗CD, 
				M_店舗.店舗名称, 
				M_企業食材.大分類CD,
				M_大分類.大分類名称,
				M_企業食材.中分類CD,
				S_仕入日次実績F.企業食材CD,
				M_企業食材.企業食材名称
			ORDER BY
				CASE @SelectTani WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,
				M_企業食材.大分類CD,
				M_企業食材.中分類CD,
				S_仕入日次実績F.店舗CD,
				S_仕入日次実績F.企業食材CD
	
	
			IF @@error <> 0 GOTO ERROR_ROLLBACK
		

			END


		/*-------------------------------------*/
		/* ループカウンタ２・開始文字位置２の数を加算する */
		/*-------------------------------------*/
		SET @intIdx2 = @intIdx2 + 1
		SET @intStart2 =  @intStart2 + 9
	
	
	END


	
	/*-------------------------------------*/
	/* ループカウンタ１・開始文字位置１の数を加算する */
	/*-------------------------------------*/
	SET @intIdx1 = @intIdx1 + 1
	SET @intStart1 =  @intStart1 + 5


END


/*------------------------*/
/* WS_食材別仕入高存在チェック */
/*------------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=WS_食材別仕入高.企業CD
FROM 
	WS_食材別仕入高 
WHERE 
	WS_食材別仕入高.企業CD=@KigyoCd
AND 	WS_食材別仕入高.SESSIONID=@SessionID
AND	WS_食材別仕入高.作成日時=@SystemDate


IF @numChkCd=0
	BEGIN
	SET @intError=100
	IF @intError <> 0 GOTO ERROR_ROLLBACK
	END


/*----------------*/
/* 正常終了時の処理  */
/*----------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN 0 


/*--------------*/
/* エラー時の処理  */
/*-------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION
RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

