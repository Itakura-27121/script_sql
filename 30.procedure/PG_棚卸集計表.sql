if exists (select * from dbo.sysobjects where id = object_id(N'[PG_棚卸集計表]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_棚卸集計表
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE PG_棚卸集計表
     @intKigyoCd 		int
    ,@vcrTenpoCd 		varchar(8)		/* 店舗CD（NOSELECT含） */
    ,@vcrDateFrom 		varchar(10)
    ,@vcrDateTo 		varchar(10)
	,@intTankaKbn		int
	,@vcrShimeYM		varchar(7)
	,@intKessanbi 		int				/* 決算日 */
    ,@intGetsudoFlg		int				/* 月度ﾌﾗｸﾞ */
    ,@vcrSessionID 		varchar(20)      /* ｾｯｼｮﾝID */
    ,@vcrSysDate 		varchar(19)      /* 作成日時 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : PG_棚卸集計表
//  版数　　 : 001
//  機能概要 : 前回棚卸日から今回棚卸日までの各入出庫金額を取得
//  引数　　 : @intKigyoCd 		int          :企業CD    
//  　　　　 : @intTenpoCd 		int          :店舗CD 
//  　　　　 : @vcrSyokuzaiCd 	varchar(13)  :食材CD
//  　　　　 : @vcrDateFrom 	varchar(10)  :指定日(From)…対象日From
//  　　　　 : @vcrDateTo 		varchar(10)  :指定日(To)…棚卸日
//  戻り値　 : 
//  　　　　 : 
//  備考　　 :
//  更新履歴 : 2002/05/16 Rev 1.0.0 by 中本
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
SET NoCount ON

DECLARE @vcrSQL_INSERT		varchar(8000)	/* SQL */
DECLARE @vcrSQL				varchar(8000)	/* SQL */
DECLARE @vcrSQL_ZenTana		varchar(8000)	/* SQL */
DECLARE @vcrSQL_KonTana		varchar(8000)	/* SQL */
DECLARE @vcrSQL_ShiireN		varchar(8000)	/* SQL */
DECLARE @vcrSQL_HurikaeN	varchar(8000)	/* SQL */
DECLARE @vcrSQL_UriageS		varchar(8000)	/* SQL */
DECLARE @vcrSQL_UriageS_U	varchar(8000)	/* SQL */
DECLARE @vcrSQL_NyuryokuS	varchar(8000)	/* SQL */
DECLARE @vcrSQL_NyuryokuS_U	varchar(8000)	/* SQL */
DECLARE @vcrSQL_HurikaeS	varchar(8000)	/* SQL */
DECLARE @vcrSQL_HaikiS		varchar(8000)	/* SQL */
DECLARE @vcrSQL_HaikiS_U	varchar(8000)	/* SQL */
DECLARE @vcrRirekiYM		varchar(7)		/* G_在庫履歴Fの年月 */
DECLARE @vcrRirekiFrom		varchar(10)		/* G_在庫履歴Fの年月の開始日 */
DECLARE @vcrRirekiTo		varchar(10)		/* G_在庫履歴Fの年月の終了日 */
DECLARE @vcrSQL_GroupBy 	varchar(8000)
DECLARE @vcrTankaNm			varchar(22)		/* 単価計算区分名 */

IF @intTankaKbn = 0
	SET @vcrTankaNm = '当月末最終仕入出庫単価'
ELSE
	SET @vcrTankaNm = '当月末月別総平均単価'

SET @vcrSQL_INSERT = 'INSERT INTO WG_棚卸集計表('
				   + 'SESSIONID,作成日時,店舗CD,店舗名称,大分類CD,大分類名称'
				   + ',前回棚卸金額,今回棚卸金額,仕入入庫金額,移動入庫金額,売上出庫金額,入力出庫金額,移動出庫金額,廃棄出庫金額) '
SET @vcrSQL= 'SELECT '
		   + '''' + @vcrSessionID + '''' + ',' + '''' + @vcrSysDate + ''''
		   + ',A_棚卸集計.店舗CD,M_店舗.店舗名称,A_大分類.大分類CD,A_大分類.大分類名称'
		   + ',CASE WHEN SUM(A_棚卸集計.前回棚卸金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.前回棚卸金額) END as 前回棚卸金額'
		   + ',CASE WHEN SUM(A_棚卸集計.今回棚卸金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.今回棚卸金額) END as 今回棚卸金額'
		   + ',CASE WHEN SUM(A_棚卸集計.仕入金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.仕入金額) END as 仕入金額'
		   + ',CASE WHEN SUM(A_棚卸集計.振替入庫金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.振替入庫金額) END as 振替入庫金額'
		   + ',CASE WHEN SUM(A_棚卸集計.振替出庫金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.振替出庫金額) END as 振替出庫金額'
		   + ',CASE WHEN SUM(A_棚卸集計.売上出庫金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.売上出庫金額) END as 売上出庫金額'
		   + ',CASE WHEN SUM(A_棚卸集計.入力出庫金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.入力出庫金額) END as 入力出庫金額'
		   + ',CASE WHEN SUM(A_棚卸集計.廃棄出庫金額) IS NULL THEN 0 ELSE SUM(A_棚卸集計.廃棄出庫金額) END as 廃棄出庫金額'
		   + ' FROM('
		   + 'SELECT A_今回棚卸F.企業CD,A_今回棚卸F.店舗CD,A_今回棚卸F.企業食材CD'
		   + ',SUM(A_前回棚卸F.棚卸金額) as 前回棚卸金額'
		   + ',SUM(A_今回棚卸F.棚卸金額) as 今回棚卸金額'
		   + ',SUM(A_仕入F.仕入金額) as 仕入金額'
		   + ',SUM(A_振替入庫F.振替金額) as 振替入庫金額'
		   + ',SUM(A_振替出庫F.振替金額) as 振替出庫金額'
		   + ',SUM(A_売上出庫F.出庫金額) as 売上出庫金額'
		   + ',SUM(A_入力出庫F.出庫金額) as 入力出庫金額'
		   + ',SUM(A_廃棄出庫F.廃棄出庫金額) as 廃棄出庫金額'
		   + ' FROM'

/*-----今回棚卸金額---------------------------------------------------------------------------------------------------- */
IF @vcrShimeYM IS NULL OR @vcrShimeYM = '' OR @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
BEGIN 
	SET @vcrSQL_KonTana = '(SELECT G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD,SUM(G_棚卸F.棚卸金額) as 棚卸金額' 
						+ ' FROM G_棚卸F' 
						+ ' WHERE G_棚卸F.企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_KonTana = @vcrSQL_KonTana + ' AND G_棚卸F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_KonTana = @vcrSQL_KonTana
						+ ' AND G_棚卸F.年月日=' + '''' + @vcrDateTo + ''''
						+ ' GROUP BY G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD)'
END
ELSE
BEGIN
	SET @vcrSQL_KonTana = '(SELECT G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD,SUM(G_在庫履歴F.' + @vcrTankaNm + '*G_棚卸F.棚卸数) as 棚卸金額' 
						+ ' FROM G_棚卸F'
						+ ' LEFT JOIN ('
						+ 'SELECT 企業CD,店舗CD,部門CD,企業食材CD,' + @vcrTankaNm 
						+ ' FROM G_在庫履歴F' 
						+ ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_KonTana = @vcrSQL_KonTana + ' AND 店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_KonTana = @vcrSQL_KonTana 
						+ ' AND 年月=' + '''' + CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg)) + '''' + ') as G_在庫履歴F ON'
						+ ' G_在庫履歴F.企業CD=G_棚卸F.企業CD'
						+ ' AND G_在庫履歴F.店舗CD=G_棚卸F.店舗CD'
						+ ' AND G_在庫履歴F.部門CD=G_棚卸F.部門CD'
						+ ' AND G_在庫履歴F.企業食材CD=G_棚卸F.企業食材CD'
						+ ' WHERE G_棚卸F.企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_KonTana = @vcrSQL_KonTana + ' AND G_棚卸F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_KonTana = @vcrSQL_KonTana
						+ ' AND G_棚卸F.年月日=' + '''' + @vcrDateTo + ''''
						+ ' GROUP BY G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD)'
END
SET @vcrSQL_KonTana = @vcrSQL_KonTana + ' AS A_今回棚卸F'


/*-----前回棚卸金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_ZenTana = ' LEFT JOIN ' 
IF @vcrShimeYM IS NULL OR @vcrShimeYM = '' OR @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg))
BEGIN 
	SET @vcrSQL_ZenTana = @vcrSQL_ZenTana 
						+ '(SELECT G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD,SUM(G_棚卸F.棚卸金額) as 棚卸金額' 
						+ ' FROM G_棚卸F' 
						+ ' WHERE G_棚卸F.企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_ZenTana = @vcrSQL_ZenTana + ' AND G_棚卸F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_ZenTana = @vcrSQL_ZenTana
						+ ' AND G_棚卸F.年月日=' + '''' + @vcrDateFrom + ''''
						+ ' GROUP BY G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD)'
END
ELSE
BEGIN
	SET @vcrSQL_ZenTana = @vcrSQL_ZenTana
						+ '(SELECT G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD,SUM(G_在庫履歴F.' + @vcrTankaNm + '*G_棚卸F.棚卸数) as 棚卸金額' 
						+ ' FROM G_棚卸F'
						+ ' LEFT JOIN ('
						+ 'SELECT 企業CD,店舗CD,部門CD,企業食材CD,' + @vcrTankaNm  
						+ ' FROM G_在庫履歴F' 
						+ ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_ZenTana = @vcrSQL_ZenTana + ' AND 店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_ZenTana = @vcrSQL_ZenTana 
						+ ' AND 年月=' + '''' + CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg)) + '''' + ') as G_在庫履歴F ON'
						+ ' G_在庫履歴F.企業CD=G_棚卸F.企業CD'
						+ ' AND G_在庫履歴F.店舗CD=G_棚卸F.店舗CD'
						+ ' AND G_在庫履歴F.部門CD=G_棚卸F.部門CD'
						+ ' AND G_在庫履歴F.企業食材CD=G_棚卸F.企業食材CD'
						+ ' WHERE G_棚卸F.企業CD=' + CONVERT(varchar,@intKigyoCd) 
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_ZenTana = @vcrSQL_ZenTana + ' AND G_棚卸F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_ZenTana = @vcrSQL_ZenTana
						+ ' AND G_棚卸F.年月日=' + '''' + @vcrDateFrom + ''''
						+ ' GROUP BY G_棚卸F.企業CD,G_棚卸F.店舗CD,G_棚卸F.企業食材CD)'
END
SET @vcrSQL_ZenTana = @vcrSQL_ZenTana + ' AS A_前回棚卸F'
					+ ' ON A_今回棚卸F.企業CD = A_前回棚卸F.企業CD'
					+ ' AND A_今回棚卸F.店舗CD = A_前回棚卸F.店舗CD'
					+ ' AND A_今回棚卸F.企業食材CD = A_前回棚卸F.企業食材CD'

/*-----仕入入庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_ShiireN = ' LEFT JOIN '
					+ '(SELECT S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票MF.企業食材CD,SUM(CASE WHEN S_仕入伝票HF.伝票区分=0 THEN S_仕入伝票MF.仕入金額 ELSE -1*S_仕入伝票MF.仕入金額 END) as 仕入金額' 
					+ ' FROM S_仕入伝票MF INNER JOIN S_仕入伝票HF ON'
					+ '	S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号'
					+ ' WHERE S_仕入伝票HF.企業CD=' + CONVERT(varchar,@intKigyoCd)  
IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
	SET @vcrSQL_ShiireN = @vcrSQL_ShiireN + ' AND S_仕入伝票HF.店舗CD=' + @vcrTenpoCd
SET @vcrSQL_ShiireN = @vcrSQL_ShiireN + ' AND S_仕入伝票HF.精算仕入日>' + '''' + @vcrDateFrom + ''''
					+ ' AND S_仕入伝票HF.精算仕入日<=' + '''' + @vcrDateTo + '''' 
					+ ' GROUP BY S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票MF.企業食材CD'
					+ ' ) as A_仕入F ON' 
					+ ' A_今回棚卸F.企業CD = A_仕入F.企業CD'
					+ ' AND A_今回棚卸F.店舗CD = A_仕入F.店舗CD'
					+ ' AND A_今回棚卸F.企業食材CD = A_仕入F.企業食材CD'

/*-----振替入庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_HurikaeN = ' LEFT JOIN '
					 + '(SELECT G_振替F.企業CD'
					 + ',CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替元店舗CD ELSE G_振替F.振替先店舗CD END as 店舗CD'
					 + ',G_振替F.企業食材CD'
					 + ',SUM(CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN -1*G_振替F.振替金額 ELSE G_振替F.振替金額 END) as 振替金額 '
					 + ' FROM G_振替F LEFT JOIN M_店舗 ON'
					 + ' G_振替F.企業CD = M_店舗.企業CD' 
					 + ' AND G_振替F.振替元店舗CD = M_店舗.店舗CD'
					 + ' WHERE G_振替F.企業CD=' + CONVERT(varchar,@intKigyoCd)
IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
	SET @vcrSQL_HurikaeN = @vcrSQL_HurikaeN + 'AND CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替元店舗CD ELSE G_振替F.振替先店舗CD END ='
						 + @vcrTenpoCd
SET @vcrSQL_HurikaeN = @vcrSQL_HurikaeN + ' AND G_振替F.振替日>' + '''' + @vcrDateFrom + '''' 
					 + ' AND G_振替F.振替日<=' + '''' + @vcrDateTo + ''''
					 + ' GROUP BY G_振替F.企業CD'
					 + ',CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替元店舗CD ELSE G_振替F.振替先店舗CD END'
					 + ',G_振替F.企業食材CD'
					 + ') AS A_振替入庫F ON'
					 + ' A_今回棚卸F.企業CD = A_振替入庫F.企業CD'
					 + ' AND A_今回棚卸F.店舗CD = A_振替入庫F.店舗CD'
					 + ' AND A_今回棚卸F.企業食材CD = A_振替入庫F.企業食材CD'

/*-----売上出庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_UriageS = ' LEFT JOIN ' 
					+ '(SELECT A_出庫F.企業CD,A_出庫F.店舗CD as 店舗CD,A_出庫F.企業食材CD,SUM(A_出庫F.出庫金額) as 出庫金額'
					+ ' FROM '

SET @vcrSQL_UriageS_U = ''
IF @vcrShimeYM IS NULL OR @vcrShimeYM = '' OR @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg)) 		
BEGIN
	SET @vcrSQL_UriageS = @vcrSQL_UriageS + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_出庫F.出庫金額) as 出庫金額'
		 				+ ' FROM G_出庫F' 
					 	+ ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_UriageS = @vcrSQL_UriageS + ' AND G_出庫F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_UriageS = @vcrSQL_UriageS + ' AND G_出庫F.出庫日>' + '''' + @vcrDateFrom + '''' 
						 + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + ''''
						 + ' AND G_出庫F.出庫区分=0'
						 + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
END
ELSE
BEGIN
	/* 前回棚卸日From～最新締年月までを取得 */
	SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg))
	WHILE @vcrRirekiYM <= @vcrShimeYM AND @vcrRirekiYM <= CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_在庫履歴F.年月のFrom、To取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrRirekiYM,@intKessanbi,@intGetsudoFlg)

		/* 検索の対象期間 */
		IF @vcrRirekiFrom < @vcrDateFrom 
			SET @vcrRirekiFrom = @vcrDateFrom
		IF @vcrRirekiTo > @vcrDateTo 
			SET @vcrRirekiTo = @vcrDateTo

		IF @vcrSQL_UriageS_U <> ''
			SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' UNION '

		SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_在庫履歴F.' + @vcrTankaNm + '*G_出庫F.出庫数量) as 出庫金額'
							  + ' FROM G_出庫F LEFT JOIN ('
							  + 'SELECT 企業CD,店舗CD,部門CD,企業食材CD,' + @vcrTankaNm
							  + ' FROM G_在庫履歴F'
							  + ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' AND G_在庫履歴F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' AND 年月=' + '''' + @vcrRirekiYM + '''' + ') as G_在庫履歴F ON'
							  + ' G_在庫履歴F.企業CD=G_出庫F.企業CD'
							  + ' AND G_在庫履歴F.店舗CD=G_出庫F.店舗CD'
							  + ' AND G_在庫履歴F.部門CD=G_出庫F.部門CD'
							  + ' AND G_在庫履歴F.企業食材CD=G_出庫F.企業食材CD'
							  + ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
							  + ' AND G_出庫F.出庫日>' + '''' + @vcrDateFrom + '''' 
						      + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + '''' 
							  + ' AND G_出庫F.出庫区分=0'
							  + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
		/* 次月の年月取得 */
		SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,1,CONVERT(datetime,@vcrRirekiFrom)),120),'-','/'),@intKessanbi,@intGetsudoFlg))
	END

	IF @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_出庫Fの検索開始日取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrShimeYM,@intKessanbi,@intGetsudoFlg)

		IF @vcrSQL_UriageS_U <> ''
			SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' UNION '

		SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_出庫F.出庫金額) as 出庫金額'
			 				+ ' FROM G_出庫F' 
						 	+ ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' AND G_出庫F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_UriageS_U = @vcrSQL_UriageS_U + ' AND G_出庫F.出庫日>' + '''' + @vcrRirekiTo + '''' 
							 + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + ''''
							 + ' AND G_出庫F.出庫区分=0'
							 + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
	END
END
IF @vcrSQL_UriageS_U <> ''
	SET @vcrSQL_UriageS = @vcrSQL_UriageS + '(' + @vcrSQL_UriageS_U + ')'
SET @vcrSQL_UriageS = @vcrSQL_UriageS + ' AS A_出庫F'
					+ ' GROUP BY A_出庫F.企業CD,A_出庫F.店舗CD,A_出庫F.企業食材CD'
					+ ')AS A_売上出庫F ON'
					+ ' A_今回棚卸F.企業CD = A_売上出庫F.企業CD'
					+ ' AND A_今回棚卸F.店舗CD = A_売上出庫F.店舗CD'
					+ ' AND A_今回棚卸F.企業食材CD = A_売上出庫F.企業食材CD'

/*-----入力出庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_NyuryokuS = ' LEFT JOIN ' 
					+ '(SELECT A_出庫F.企業CD,A_出庫F.店舗CD as 店舗CD,A_出庫F.企業食材CD,SUM(A_出庫F.出庫金額) as 出庫金額'
					+ ' FROM '

SET @vcrSQL_NyuryokuS_U = ''
IF @vcrShimeYM IS NULL OR @vcrShimeYM = '' OR @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg)) 		
BEGIN
	SET @vcrSQL_NyuryokuS = @vcrSQL_NyuryokuS + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_出庫F.出庫金額) as 出庫金額'
		 				+ ' FROM G_出庫F' 
					 	+ ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_NyuryokuS = @vcrSQL_NyuryokuS + ' AND G_出庫F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_NyuryokuS = @vcrSQL_NyuryokuS + ' AND G_出庫F.出庫日>' + '''' + @vcrDateFrom + '''' 
						 + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + ''''
						 + ' AND G_出庫F.出庫区分=1'
						 + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
END
ELSE
BEGIN
	/* 前回棚卸日From～最新締年月までを取得 */
	SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg))
	WHILE @vcrRirekiYM <= @vcrShimeYM AND @vcrRirekiYM <= CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_在庫履歴F.年月のFrom、To取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrRirekiYM,@intKessanbi,@intGetsudoFlg)

		/* 検索の対象期間 */
		IF @vcrRirekiFrom < @vcrDateFrom 
			SET @vcrRirekiFrom = @vcrDateFrom
		IF @vcrRirekiTo > @vcrDateTo 
			SET @vcrRirekiTo = @vcrDateTo

		IF @vcrSQL_NyuryokuS_U <> ''
			SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' UNION '

		SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_在庫履歴F.' + @vcrTankaNm + '*G_出庫F.出庫数量) as 出庫金額'
							  + ' FROM G_出庫F LEFT JOIN ('
							  + 'SELECT 企業CD,店舗CD,部門CD,企業食材CD,' + @vcrTankaNm
							  + ' FROM G_在庫履歴F'
							  + ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' AND G_在庫履歴F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' AND 年月=' + '''' + @vcrRirekiYM + '''' + ') as G_在庫履歴F ON'
							  + ' G_在庫履歴F.企業CD=G_出庫F.企業CD'
							  + ' AND G_在庫履歴F.店舗CD=G_出庫F.店舗CD'
							  + ' AND G_在庫履歴F.部門CD=G_出庫F.部門CD'
							  + ' AND G_在庫履歴F.企業食材CD=G_出庫F.企業食材CD'
							  + ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
							  + ' AND G_出庫F.出庫日>' + '''' + @vcrDateFrom + '''' 
						      + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + '''' 
							  + ' AND G_出庫F.出庫区分=1'
							  + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
		/* 次月の年月取得 */
		SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,1,CONVERT(datetime,@vcrRirekiFrom)),120),'-','/'),@intKessanbi,@intGetsudoFlg))

	END

	IF @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_在庫履歴F.年月のFrom、To取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrShimeYM,@intKessanbi,@intGetsudoFlg)

		IF @vcrSQL_NyuryokuS_U <> ''
			SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' UNION '

		SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + '(SELECT G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD,SUM(G_出庫F.出庫金額) as 出庫金額'
			 				+ ' FROM G_出庫F' 
						 	+ ' WHERE G_出庫F.企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' AND G_出庫F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_NyuryokuS_U = @vcrSQL_NyuryokuS_U + ' AND G_出庫F.出庫日>' + '''' + @vcrRirekiTo + '''' 
							 + ' AND G_出庫F.出庫日<=' + '''' + @vcrDateTo + ''''
							 + ' AND G_出庫F.出庫区分=1'
							 + ' GROUP BY G_出庫F.企業CD,G_出庫F.店舗CD,G_出庫F.企業食材CD)'
	END
END

IF @vcrSQL_NyuryokuS_U <> ''
	SET @vcrSQL_NyuryokuS = @vcrSQL_NyuryokuS + '(' + @vcrSQL_NyuryokuS_U + ')'
SET @vcrSQL_NyuryokuS = @vcrSQL_NyuryokuS + ' AS A_出庫F'
					  + ' GROUP BY A_出庫F.企業CD,A_出庫F.店舗CD,A_出庫F.企業食材CD'
					  + ')AS A_入力出庫F ON'
					  + ' A_今回棚卸F.企業CD = A_入力出庫F.企業CD'
					  + ' AND A_今回棚卸F.店舗CD = A_入力出庫F.店舗CD'
					  + ' AND A_今回棚卸F.企業食材CD = A_入力出庫F.企業食材CD'

/*-----振替出庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_HurikaeS = ' LEFT JOIN '
					 + '(SELECT G_振替F.企業CD'
					 + ',CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替先店舗CD ELSE G_振替F.振替元店舗CD END as 店舗CD'
					 + ',G_振替F.企業食材CD'
					 + ',SUM(CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN -1*G_振替F.振替金額 ELSE G_振替F.振替金額 END) as 振替金額 '
					 + ' FROM G_振替F LEFT JOIN M_店舗 ON'
					 + ' G_振替F.企業CD = M_店舗.企業CD' 
					 + ' AND G_振替F.振替先店舗CD = M_店舗.店舗CD'
					 + ' WHERE G_振替F.企業CD=' + CONVERT(varchar,@intKigyoCd)
IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
	SET @vcrSQL_HurikaeS = @vcrSQL_HurikaeS + 'AND CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替先店舗CD ELSE G_振替F.振替元店舗CD END = '
					 	 + @vcrTenpoCd
SET @vcrSQL_HurikaeS = @vcrSQL_HurikaeS + ' AND G_振替F.振替日>' + '''' + @vcrDateFrom + '''' 
					 + ' AND G_振替F.振替日<=' + '''' + @vcrDateTo + ''''
					 + ' GROUP BY G_振替F.企業CD'
					 + ',CASE WHEN G_振替F.振替区分 = 1 AND M_店舗.店舗区分 = 0 THEN G_振替F.振替先店舗CD ELSE G_振替F.振替元店舗CD END'
					 + ',G_振替F.企業食材CD'
					 + ') AS A_振替出庫F ON'
					 + ' A_今回棚卸F.企業CD = A_振替出庫F.企業CD'
					 + ' AND A_今回棚卸F.店舗CD = A_振替出庫F.店舗CD'
					 + ' AND A_今回棚卸F.企業食材CD = A_振替出庫F.企業食材CD'

/*-----廃棄出庫金額---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_HaikiS = ' LEFT JOIN ' 
					+ '(SELECT A_廃棄F.企業CD,A_廃棄F.店舗CD as 店舗CD,A_廃棄F.企業食材CD,SUM(A_廃棄F.廃棄金額) as 廃棄出庫金額'
					+ ' FROM '

SET @vcrSQL_HaikiS_U = ''
IF @vcrShimeYM IS NULL OR @vcrShimeYM = '' OR @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg)) 		
BEGIN
	SET @vcrSQL_HaikiS = @vcrSQL_HaikiS + '(SELECT G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD,SUM(G_食材廃棄F.廃棄金額) as 廃棄金額'
		 				+ ' FROM G_食材廃棄F' 
					 	+ ' WHERE G_食材廃棄F.企業CD=' + CONVERT(varchar,@intKigyoCd)
	IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
		SET @vcrSQL_HaikiS = @vcrSQL_HaikiS + ' AND G_食材廃棄F.店舗CD=' + @vcrTenpoCd
	SET @vcrSQL_HaikiS = @vcrSQL_HaikiS + ' AND G_食材廃棄F.廃棄日>' + '''' + @vcrDateFrom + '''' 
						 + ' AND G_食材廃棄F.廃棄日<=' + '''' + @vcrDateTo + ''''
						 + ' AND G_食材廃棄F.廃棄区分=1'
						 + ' GROUP BY G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD)'
END
ELSE
BEGIN
	/* 前回棚卸日From～最新締年月までを取得 */
	SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateFrom,@intKessanbi,@intGetsudoFlg))
	WHILE @vcrRirekiYM <= @vcrShimeYM AND @vcrRirekiYM <= CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_在庫履歴F.年月のFrom、To取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrRirekiYM,@intKessanbi,@intGetsudoFlg)

		/* 検索の対象期間 */
		IF @vcrRirekiFrom < @vcrDateFrom 
			SET @vcrRirekiFrom = @vcrDateFrom
		IF @vcrRirekiTo > @vcrDateTo 
			SET @vcrRirekiTo = @vcrDateTo

		IF @vcrSQL_HaikiS_U <> ''
			SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' UNION '

		SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + '(SELECT G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD,SUM(G_在庫履歴F.' + @vcrTankaNm + '*G_食材廃棄F.廃棄数量) as 廃棄金額'
							  + ' FROM G_食材廃棄F LEFT JOIN ('
							  + 'SELECT 企業CD,店舗CD,部門CD,企業食材CD,' + @vcrTankaNm
							  + ' FROM G_在庫履歴F'
							  + ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' AND G_在庫履歴F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' AND 年月=' + '''' + @vcrRirekiYM + '''' + ') as G_在庫履歴F ON'
							  + ' G_在庫履歴F.企業CD=G_食材廃棄F.企業CD'
							  + ' AND G_在庫履歴F.店舗CD=G_食材廃棄F.店舗CD'
							  + ' AND G_在庫履歴F.部門CD=G_食材廃棄F.部門CD'
							  + ' AND G_在庫履歴F.企業食材CD=G_食材廃棄F.企業食材CD'
							  + ' WHERE G_食材廃棄F.企業CD=' + CONVERT(varchar,@intKigyoCd)
							  + ' AND G_食材廃棄F.廃棄日>' + '''' + @vcrDateFrom + '''' 
						      + ' AND G_食材廃棄F.廃棄日<=' + '''' + @vcrDateTo + '''' 
							  + ' GROUP BY G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD)'
		/* 次月の年月取得 */
		SET @vcrRirekiYM = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,1,CONVERT(datetime,@vcrRirekiFrom)),120),'-','/'),@intKessanbi,@intGetsudoFlg))

	END

	IF @vcrShimeYM < CONVERT(varchar(7),dbo.fn_GetGetsudo(@vcrDateTo,@intKessanbi,@intGetsudoFlg))
	BEGIN
		/* G_在庫履歴F.年月のFrom、To取得 */
		SELECT
			@vcrRirekiFrom = 開始日
			,@vcrRirekiTo = 終了日
		FROM
			dbo.fn_GetGetsudoHanni(@vcrShimeYM,@intKessanbi,@intGetsudoFlg)

		IF @vcrSQL_HaikiS_U <> ''
			SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' UNION '

		SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + '(SELECT G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD,SUM(G_食材廃棄F.廃棄金額) as 廃棄金額'
			 				+ ' FROM G_食材廃棄F' 
						 	+ ' WHERE G_食材廃棄F.企業CD=' + CONVERT(varchar,@intKigyoCd)
		IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
			SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' AND G_食材廃棄F.店舗CD=' + @vcrTenpoCd
		SET @vcrSQL_HaikiS_U = @vcrSQL_HaikiS_U + ' AND G_食材廃棄F.廃棄日>' + '''' + @vcrRirekiTo + '''' 
							 + ' AND G_食材廃棄F.廃棄日<=' + '''' + @vcrDateTo + ''''
							 + ' GROUP BY G_食材廃棄F.企業CD,G_食材廃棄F.店舗CD,G_食材廃棄F.企業食材CD)'
	END
END

IF @vcrSQL_HaikiS_U <> ''
	SET @vcrSQL_HaikiS = @vcrSQL_HaikiS + '(' + @vcrSQL_HaikiS_U + ')'
SET @vcrSQL_HaikiS = @vcrSQL_HaikiS + ' AS A_廃棄F'
				   + ' GROUP BY A_廃棄F.企業CD,A_廃棄F.店舗CD,A_廃棄F.企業食材CD'
				   + ')AS A_廃棄出庫F ON'
				   + ' A_今回棚卸F.企業CD = A_廃棄出庫F.企業CD'
				   + ' AND A_今回棚卸F.店舗CD = A_廃棄出庫F.店舗CD'
				   + ' AND A_今回棚卸F.企業食材CD = A_廃棄出庫F.企業食材CD'

/*-----GROUP BY句---------------------------------------------------------------------------------------------------- */
SET @vcrSQL_GroupBy = ' GROUP BY A_今回棚卸F.企業CD,A_今回棚卸F.店舗CD,A_今回棚卸F.企業食材CD) as A_棚卸集計'
				    + ' LEFT JOIN ('
				    + ' SELECT VM_企業店舗食材.企業CD,VM_企業店舗食材.店舗CD,VM_企業店舗食材.大分類CD,VM_企業店舗食材.企業食材CD,M_大分類.大分類名称'
					+ ' FROM VM_企業店舗食材 LEFT JOIN M_大分類 ON'
					+ ' VM_企業店舗食材.企業CD = M_大分類.企業CD'
				    + ' AND VM_企業店舗食材.大分類CD = M_大分類.大分類CD) as A_大分類 ON'
					+ ' A_棚卸集計.企業CD = A_大分類.企業CD'
					+ ' AND A_棚卸集計.店舗CD = A_大分類.店舗CD'
					+ ' AND A_棚卸集計.企業食材CD = A_大分類.企業食材CD LEFT JOIN ('
					+ ' SELECT 企業CD,店舗CD,店舗名称 '
					+ ' FROM M_店舗 '
				    + ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd)
IF @vcrTenpoCd <> 'NOSELECT'	/* 店舗指定時 */
	SET @vcrSQL_GroupBy = @vcrSQL_GroupBy + ' AND 店舗CD=' + @vcrTenpoCd
SET @vcrSQL_GroupBy = @vcrSQL_GroupBy + ') as M_店舗 ON'
					+ ' A_棚卸集計.企業CD = M_店舗.企業CD'
					+ ' AND A_棚卸集計.店舗CD = M_店舗.店舗CD'
					+ ' GROUP BY A_棚卸集計.企業CD,A_棚卸集計.店舗CD,M_店舗.店舗名称,A_大分類.大分類CD,A_大分類.大分類名称'
					+ ' ORDER BY A_棚卸集計.企業CD,A_棚卸集計.店舗CD,A_大分類.大分類CD'


EXECUTE(@vcrSQL_INSERT + @vcrSQL + @vcrSQL_KonTana + @vcrSQL_ZenTana + @vcrSQL_ShiireN + @vcrSQL_HurikaeN + @vcrSQL_UriageS + @vcrSQL_NyuryokuS + @vcrSQL_HurikaeS + @vcrSQL_HaikiS + @vcrSQL_GroupBy) 

IF @@error <> 0 RETURN @@error

RETURN 0