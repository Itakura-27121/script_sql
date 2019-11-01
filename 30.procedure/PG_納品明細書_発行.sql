SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PG_納品明細書_発行

GO

CREATE                     PROCEDURE PG_納品明細書_発行
	 @varSessionID varchar(20)		/* ｾｯｼｮﾝID */
	,@varWKDate varchar(19)			/* WKファイル更新日付 */
	,@lngKigyoCd int				/* 企業CD */
	,@varTenpoCd varchar(8)			/* 店舗CD */
	,@varBumonCd varchar(8)			/* 部門CD */
	,@varDateF varchar(10)			/* 納品日FROM */
	,@varDateT varchar(10)			/* 納品日TO */
	,@intShutsuKbn int				/* 出力区分【0：確定分のみ  1：全て】 */
	,@intHakkoKbn int				/* 発行区分【0：発行  1：再発行】 */

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PG_納品明細書_発行
//  版数	: 001
//  機能概要: G_振替F・H_発注Fからﾃﾞｰﾀを抽出（レポート用）
//  引数	: @varSessionID		ｾｯｼｮﾝID
			  @varWKDate		WKファイル更新日付
			  @lngKigyoCd		企業CD
			  @varTenpoCd		店舗CD
			  @varBumonCd		部門CD
			  @varDateF 		納品日（FROM）
			  @varDateT 		納品日（TO）
			  @intShutsuKbn		出力区分【0：確定分のみ 1：全て】
			  @intHakkoKbn		発行区分【0：発行   1：再発行】

//  戻り値	:
//  備考	:
//  更新履歴　: 2002/02/20 	Rev 1.0.0 	by 高松
//  更新履歴　: 2003/12/02 	Rev 3.12.2 振替先で絞り込んでいるのを振替元で絞り込むように変更	by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON


/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @varSQL	 varchar(7000)	/* SQL文 */

/*------------------*/
/*       処理       */
/*------------------*/


	SET @varSQL = ''
	
	SET @varSQL = @varSQL + 'INSERT INTO WG_納品明細書 ( '
	SET @varSQL = @varSQL + '        企業CD,'
	SET @varSQL = @varSQL + '        SESSIONID,'
	SET @varSQL = @varSQL + '        作成日時,'
	SET @varSQL = @varSQL + '        選択,'
	SET @varSQL = @varSQL + '        配送部門CD,'
	SET @varSQL = @varSQL + '        配送部門名称,'
	SET @varSQL = @varSQL + '        店舗CD,'
	SET @varSQL = @varSQL + '        店舗名称,'
	SET @varSQL = @varSQL + '        部門CD,'
	SET @varSQL = @varSQL + '        部門名称,'
	SET @varSQL = @varSQL + '        納品日,'
	SET @varSQL = @varSQL + '        発注日,'
	SET @varSQL = @varSQL + '        企業食材CD,'
	SET @varSQL = @varSQL + '        企業食材名称,'
	SET @varSQL = @varSQL + '        規格,'
	SET @varSQL = @varSQL + '        入数,'
	SET @varSQL = @varSQL + '        発注数量,'
	SET @varSQL = @varSQL + '        単位,'
	SET @varSQL = @varSQL + '        数量,'
	SET @varSQL = @varSQL + '        単価,'
	SET @varSQL = @varSQL + '        金額) '
	SET @varSQL = @varSQL + 'SELECT'
	SET @varSQL = @varSQL + '	        G_振替F.企業CD,'
	SET @varSQL = @varSQL + '''' +      @varSessionID + ''' AS SESSIONID,'
	SET @varSQL = @varSQL + '''' +      @varWKDate + ''' AS 作成日時,'
	SET @varSQL = @varSQL + '        0 AS 選択,'
	SET @varSQL = @varSQL + '        G_振替F.振替元店舗CD,'
	SET @varSQL = @varSQL + '        M_配送店舗.店舗名称,'
	SET @varSQL = @varSQL + '        G_振替F.振替先店舗CD,'
	SET @varSQL = @varSQL + '        M_店舗.店舗名称,'
	SET @varSQL = @varSQL + '        G_振替F.振替先部門CD,'
	SET @varSQL = @varSQL + '        VM_部門.部門名称,'
	SET @varSQL = @varSQL + '        G_振替F.振替日,'
	SET @varSQL = @varSQL + '        G_振替F.発注日,'
	SET @varSQL = @varSQL + '        G_振替F.企業食材CD,'
	SET @varSQL = @varSQL + '        M_企業食材.企業食材名称,'
	SET @varSQL = @varSQL + '        (CASE WHEN G_振替F.振替日 < VM_企業店舗食材.新仕入先開始日 THEN 規格 ELSE 新規格 END) AS 規格,'
	SET @varSQL = @varSQL + '        M_企業食材.本部入数,'
	SET @varSQL = @varSQL + '        G_振替F.発注数量,'
	SET @varSQL = @varSQL + '        M_単位.単位名称,'
	SET @varSQL = @varSQL + '        G_振替F.振替数量,'
	SET @varSQL = @varSQL + '        G_振替F.振替単価,'
	SET @varSQL = @varSQL + '        G_振替F.振替金額 '
	SET @varSQL = @varSQL + 'FROM  ((((((G_振替F'
	SET @varSQL = @varSQL + '  LEFT  JOIN M_店舗 ON'
	SET @varSQL = @varSQL + '        (G_振替F.企業CD = M_店舗.企業CD AND'
	SET @varSQL = @varSQL + '         G_振替F.振替先店舗CD = M_店舗.店舗CD))'
	SET @varSQL = @varSQL + '  LEFT  JOIN (SELECT 企業CD,店舗CD,部門CD,部門名称 FROM M_部門 UNION SELECT 企業CD,店舗CD,0 AS 部門CD,''未設定'' AS 部門名称 FROM M_店舗) VM_部門 ON'
	SET @varSQL = @varSQL + '        (G_振替F.企業CD = VM_部門.企業CD AND'
	SET @varSQL = @varSQL + '         G_振替F.振替先店舗CD = VM_部門.店舗CD AND'
	SET @varSQL = @varSQL + '         G_振替F.振替先部門CD = VM_部門.部門CD))'
	SET @varSQL = @varSQL + '  LEFT  JOIN (SELECT 企業CD,店舗CD,店舗名称 FROM M_店舗) M_配送店舗 ON'
	SET @varSQL = @varSQL + '        (G_振替F.企業CD = M_配送店舗.企業CD AND'
	SET @varSQL = @varSQL + '         G_振替F.振替元店舗CD = M_配送店舗.店舗CD)) '
	SET @varSQL = @varSQL + '  LEFT  JOIN VM_企業店舗食材 ON'
	SET @varSQL = @varSQL + '        (G_振替F.企業CD=VM_企業店舗食材.企業CD AND'
	SET @varSQL = @varSQL + '         G_振替F.振替元店舗CD=VM_企業店舗食材.店舗CD AND'
	SET @varSQL = @varSQL + '         G_振替F.企業食材CD=VM_企業店舗食材.企業食材CD))'
	SET @varSQL = @varSQL + '  LEFT  JOIN M_企業食材 ON'
	SET @varSQL = @varSQL + '        (G_振替F.企業CD=M_企業食材.企業CD AND'
	SET @varSQL = @varSQL + '         G_振替F.企業食材CD=M_企業食材.企業食材CD))'
	SET @varSQL = @varSQL + '  LEFT  JOIN M_単位 ON'
	SET @varSQL = @varSQL + '        (M_企業食材.本部発注単位  = M_単位.単位CD)) '
	SET @varSQL = @varSQL + 'WHERE    G_振替F.企業CD = ' + CONVERT(varchar,@lngKigyoCd) + ' AND'
	IF (@varTenpoCd <> 'NOSELECT')
		BEGIN
		SET @varSQL = @varSQL + '     G_振替F.振替元店舗CD = ' + CONVERT(varchar,@varTenpoCd) + ' AND'
		END
	ELSE
		BEGIN
		SET @varSQL = @varSQL + '     G_振替F.振替元店舗CD >= 0 AND'
		END
	IF (@varBumonCd <> 'NOSELECT')
		BEGIN
		SET @varSQL = @varSQL + '     G_振替F.振替元部門CD = ' + CONVERT(varchar,@varBumonCd) + ' AND'
		END
	ELSE
		BEGIN
		SET @varSQL = @varSQL + '     G_振替F.振替元部門CD >= 0 AND'
		END
	SET @varSQL = @varSQL + '         G_振替F.振替日 >= ''' + @varDateF + ''' AND '
	SET @varSQL = @varSQL + '         G_振替F.振替日 <= ''' + @varDateT + ''' AND '
	IF (@intHakkoKbn = '0')         /*【発行】   */
		BEGIN
		SET @varSQL = @varSQL + '    (G_振替F.伝票発行区分 = 0 OR G_振替F.伝票発行区分 IS NULL)'
		END
	ELSE                         /*【再発行】 */
		BEGIN
		SET @varSQL = @varSQL + '     G_振替F.伝票発行区分 = 1 '
		END
	
	/* 全ての場合 */
	IF (@intShutsuKbn = 1)
		BEGIN

		SET @varSQL = @varSQL + 'UNION '
		SET @varSQL = @varSQL + 'SELECT'
		SET @varSQL = @varSQL + '			H_発注F.企業CD,'
		SET @varSQL = @varSQL + '''' +		@varSessionID + ''' AS SESSIONID,'
		SET @varSQL = @varSQL + '''' +		@varWKDate + ''' AS 作成日時,'
		SET @varSQL = @varSQL + '        0 AS 選択,'
		SET @varSQL = @varSQL + '        H_発注F.本部配送部門CD,'
		SET @varSQL = @varSQL + '        M_配送店舗.店舗名称,'
		SET @varSQL = @varSQL + '        H_発注F.店舗CD,'
		SET @varSQL = @varSQL + '        M_店舗.店舗名称,'
		SET @varSQL = @varSQL + '        H_発注F.部門CD,'
		SET @varSQL = @varSQL + '        VM_部門.部門名称,'
		SET @varSQL = @varSQL + '        H_発注F.納品日,'
		SET @varSQL = @varSQL + '        H_発注F.発注日,'
		SET @varSQL = @varSQL + '        H_発注F.企業食材CD,'
		SET @varSQL = @varSQL + '        M_企業食材.企業食材名称,'
		SET @varSQL = @varSQL + '        (CASE WHEN H_発注F.納品日 < VM_企業店舗食材.新仕入先開始日 THEN 規格 ELSE 新規格 END) AS 規格,'
		SET @varSQL = @varSQL + '        M_企業食材.本部入数,'
		SET @varSQL = @varSQL + '        H_発注F.発注数量,'
		SET @varSQL = @varSQL + '        M_単位.単位名称,'
		SET @varSQL = @varSQL + '        ISNULL(ROUND(H_発注F.発注数量 * M_企業食材.本部入数,3),0) AS 振替数量,'
		SET @varSQL = @varSQL + '        ISNULL(M_企業食材.振替単価,0) AS 振替単価,'
		SET @varSQL = @varSQL + '        ISNULL(ROUND(M_企業食材.振替単価 * M_企業食材.本部入数 * H_発注F.発注数量,0),0) AS 振替金額 '
		
		SET @varSQL = @varSQL + 'FROM  (((((((H_発注F'
		SET @varSQL = @varSQL + '  LEFT  JOIN M_店舗 ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD = M_店舗.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.店舗CD = M_店舗.店舗CD))'
		SET @varSQL = @varSQL + '  LEFT  JOIN (SELECT 企業CD,店舗CD,部門CD,部門名称 FROM M_部門 UNION SELECT 企業CD,店舗CD,0 AS 部門CD,''未設定'' AS 部門名称 FROM M_店舗) VM_部門 ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD = VM_部門.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.店舗CD = VM_部門.店舗CD AND'
		SET @varSQL = @varSQL + '         H_発注F.部門CD = VM_部門.部門CD))'
		SET @varSQL = @varSQL + '  LEFT  JOIN (SELECT 企業CD,店舗CD,店舗名称 FROM M_店舗) M_配送店舗 ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD = M_配送店舗.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.本部配送部門CD = M_配送店舗.店舗CD)) '
		SET @varSQL = @varSQL + '  LEFT JOIN VM_企業店舗食材 ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD=VM_企業店舗食材.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.本部配送部門CD=VM_企業店舗食材.店舗CD AND'
		SET @varSQL = @varSQL + '         H_発注F.企業食材CD=VM_企業店舗食材.企業食材CD))'
		SET @varSQL = @varSQL + '  LEFT JOIN M_企業食材 ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD=M_企業食材.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.企業食材CD=M_企業食材.企業食材CD))'
		SET @varSQL = @varSQL + '  LEFT JOIN M_単位 ON'
		SET @varSQL = @varSQL + '        (M_企業食材.本部発注単位  = M_単位.単位CD)) '
		SET @varSQL = @varSQL + '  LEFT JOIN (SELECT * FROM G_振替F WHERE G_振替F.振替区分 = 0) AS VG_振替F ON'
		SET @varSQL = @varSQL + '        (H_発注F.企業CD = VG_振替F.企業CD AND'
		SET @varSQL = @varSQL + '         H_発注F.店舗CD = VG_振替F.振替先店舗CD AND'
		SET @varSQL = @varSQL + '         H_発注F.部門CD = VG_振替F.振替先部門CD AND'
		SET @varSQL = @varSQL + '         H_発注F.本部配送部門CD = VG_振替F.振替元店舗CD AND'
		SET @varSQL = @varSQL + '         H_発注F.企業食材CD = VG_振替F.企業食材CD AND'
		SET @varSQL = @varSQL + '         H_発注F.発注日 = VG_振替F.発注日 AND'
		SET @varSQL = @varSQL + '         H_発注F.納品日 = VG_振替F.振替日)) '

		SET @varSQL = @varSQL + 'WHERE    H_発注F.企業CD = ' + CONVERT(varchar,@lngKigyoCd) + ' AND'
		IF (@varTenpoCd <> 'NOSELECT')
			BEGIN
			SET @varSQL = @varSQL + '     H_発注F.本部配送部門CD = ' + CONVERT(varchar,@varTenpoCd) + ' AND'
			END
--		IF (@varBumonCd <> 'NOSELECT')
--			BEGIN
--			SET @varSQL = @varSQL + '     H_発注F.部門CD = ' + CONVERT(varchar,@varBumonCd) + ' AND'
--			END
		SET @varSQL = @varSQL + '         H_発注F.本部配送部門CD <> 0 AND'
		SET @varSQL = @varSQL + '         H_発注F.納品日 >= ''' + @varDateF + ''' AND '
		SET @varSQL = @varSQL + '         H_発注F.納品日 <= ''' + @varDateT + ''' AND '
		IF (@intHakkoKbn = '0')       /* 【発行】   */
			BEGIN
			SET @varSQL = @varSQL + '     (H_発注F.伝票発行区分 = 0 OR H_発注F.伝票発行区分 IS NULL) AND'
			END
		ELSE                         /* 【再発行】 */
			BEGIN
			SET @varSQL = @varSQL + '     H_発注F.伝票発行区分 = 1 AND'
			END
		SET @varSQL = @varSQL + '         VG_振替F.企業CD is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.振替先店舗CD is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.振替先部門CD is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.振替元店舗CD is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.企業食材CD is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.発注日 is null AND'
		SET @varSQL = @varSQL + '         VG_振替F.振替日 is null '

		END 

	EXEC(@varSQL)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

