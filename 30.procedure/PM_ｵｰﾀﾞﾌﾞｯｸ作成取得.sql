if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ作成取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ作成取得]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PM_ｵｰﾀﾞﾌﾞｯｸ作成取得
	 @SessionID varchar(20)		/* ｾｯｼｮﾝＩＤ */
	,@SysDate varchar(19)		/* 作成日時 */
	,@KigyouCd int			/* 企業CD */
	,@TenpoCd int			/* 店舗CD */
	,@HakkoKbn int			/* 発行区分（0：仕入先プレビュー 1：プレビュー） */
	,@intTenpoKbn int			/* 店舗区分（1：本部    1以外：店舗） */
	,@varSelHacchu varchar(5000)	/* 選択発注分類 */
	,@intSelHacchuCnt int		/* 選択発注分類件数 */
	,@intJyokenKbn int		/* 検索条件 */
	,@intComType int		/* 利用者区分 */
	,@ShiireCd int		/* 仕入先CD */
	,@intCodePrn int		/* コード出力区分 */



AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_ｵｰﾀﾞﾌﾞｯｸ作成取得
//  版数	: 001
//  機能概要	: 
//  引数	: 	@SessionID 		ｾｯｼｮﾝＩＤ
			@SysDate		作成日時
			@KigyouCd 		企業CD
			@TenpoCd 		店舗CD
			@HakkoKbn 		発行区分
			@intTenpoKbn	店舗区分
			@varSelHacchu	選択発注分類
			@intSelHacchuCnt	選択発注分類件数
			@intJyokenKbn	検索条件
			@intComType		利用者区分
			@ShiireCd		仕入先CD
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/15 	Ver 001 by 大谷
//  更新履歴　: 2001/04/25 	パラメータに店舗区分と発注分類追加		Ver 002  by 大谷
//  更新履歴　: 2001/11/21 	Rev 1.1.0 業態によるｵｰﾀﾞｰﾌﾞｯｸ登録を可能に			  by 高松
//  更新履歴　: 2002/04/08	仕入先PVの店舗検索時SQLに企業店舗食材をINNERJOIN  by 宮城
//  　　　　　: 2003/05/13    Rev 3.5.13 by 山村 プレビュー時も出力有無区分を見るように変更
//  　　　　　: 2003/08/27    Rev 3.8.27 by B4判対応 by 藤田
//  　　　　　: 2003/10/28    Rev 3.10.28 by 店舗選択無しの場合に出力順位が異なるバグ修正 by 山村
//  　　　　　: 2003/12/22    Rev 3.12.22 by 取扱終了日を過ぎている食材は表示しない by 山村
//  　　　　　: 2004/03/04    Rev 4.3.4 by 食材コード表示機能追加対応  by toho大森
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @chkDate	varchar(10)		/* 判断日付 */
DECLARE @numIdx int			/* ループカウンタ */
DECLARE @numStart int			/* 開始文字位置 */
DECLARE @varHacchu varchar(1000)	/* 店舗CD（カンマ区切り） */
DECLARE @varSQL	 varchar(5000)	/* SQL文 */


SET NoCount ON

SET @chkDate = SUBSTRING(@SysDate,1,10)
/*------------------*/
/*       処理      	     */
/*------------------*/

IF (@varSelHacchu <>'0')
	BEGIN

		SET @numIdx = 1
		SET @numStart = 1
		WHILE @numIdx <= @intSelHacchuCnt
		BEGIN
		
			/* 発注分類CD */
			IF (@numIdx = 1)
				SET @varHacchu = SUBSTRING(@varSelHacchu,@numStart,4)				
			ELSE
				SET @varHacchu = @varHacchu + ',' + SUBSTRING(@varSelHacchu,@numStart,4)
	
			SET @numIdx = @numIdx + 1
			SET @numStart =  @numStart + 4
		
		END

	END



IF (@HakkoKbn=0)
BEGIN
	/* 仕入先プレビュー */
	IF (@intJyokenKbn = 1)
	    BEGIN
		/* 業態 */
	    IF (@TenpoCd = 0)
		BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 ( ' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日 ) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'CASE VM_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表改ﾍﾟｰｼﾞ有無 ' +
					'WHEN 0 THEN    right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) + ''000000000000''' +
					'ELSE		right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) ' +
						        '+ ''0000''' + 
						        '+ right(''00000000'' + CONVERT(varchar,VM_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD),8) ' +
				'END,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD,' +
				'M_業態.業態名称,' +
				''''',' +
				''''',' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD,' +
				'M_業態発注分類.発注分類名称,' +
				'M_企業仕入先.仕入先CD,' + 
				'M_企業仕入先.仕入先略称,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 1)	/* 食材コードなし → 規格 */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.規格 '
						SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新規格 END,'
					END
				ELSE					/* 食材コードあり → 食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN VM_企業業態食材.規格 IS NULL OR VM_企業業態食材.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN VM_企業業態食材.新規格 IS NULL OR VM_企業業態食材.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.新規格+''】'' END) END),'

						IF (@intCodePrn = 2)	/* 業者食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
								SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.業者食材CD'
								SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新業者食材CD END,'
							END
						ELSE					/* 企業食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材CD,'
							END
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'VM_企業業態食材.大分類CD,' +
				'M_大分類.大分類名称,' +
				'VM_企業業態食材.中分類CD,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱開始日 ELSE VM_企業業態食材.新取扱開始日 END,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱終了日 ELSE VM_企業業態食材.新取扱終了日 END ' +
		'FROM ' +
			'(((((M_業態ｵｰﾀﾞﾌﾞｯｸ INNER JOIN (SELECT ' +
			'M_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD ,M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD,M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表改ﾍﾟｰｼﾞ有無 ' +
			'FROM M_業態ｵｰﾀﾞﾌﾞｯｸ出力 ' +
			'WHERE (M_業態ｵｰﾀﾞﾌﾞｯｸ出力.業態CD = 0) ' +
			'AND	(M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表出力有無 = 1)) AS VM_業態ｵｰﾀﾞﾌﾞｯｸ出力 ' +
			'ON	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD)) ' +
			'INNER JOIN M_企業仕入先 ' +
			'ON	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_企業仕入先.企業CD) ' +
			'AND 	(VM_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD = M_企業仕入先.仕入先CD)) ' +
			'INNER JOIN (SELECT ' +
					'M_企業食材.企業CD,M_企業食材.企業食材CD' +
					',M_企業食材.企業食材名称,M_企業食材.新仕入先開始日' +
					',ISNULL(M_業者企業食材.業者CD,''0'') AS 仕入先CD' +
					',ISNULL(M_業者企業食材.業者食材CD,''0'') AS 業者食材CD' +
					',ISNULL(M_業者企業食材.業者食材名称,'' '') AS 業者食材名称' +
					',ISNULL(M_業者企業食材.規格,'' '') AS 規格' +
					',ISNULL(M_業者企業食材.発注単位,''0'') AS 発注単位' +
					',ISNULL(M_業者企業食材.取扱開始日,'''') AS 取扱開始日' +
					',ISNULL(M_業者企業食材.取扱終了日,'''') AS 取扱終了日' +
					',ISNULL(新M_業者企業食材.業者CD,''0'') AS 新仕入先CD' +
					',ISNULL(新M_業者企業食材.業者食材CD,''0'') AS 新業者食材CD' +
					',ISNULL(新M_業者企業食材.業者食材名称,'' '') AS 新業者食材名称' +
					',ISNULL(新M_業者企業食材.規格,'' '') AS 新規格' +
					',ISNULL(新M_業者企業食材.発注単位,''0'') AS 新発注単位 ' +
					',ISNULL(新M_業者企業食材.取扱開始日,'''') AS 新取扱開始日' +
					',ISNULL(新M_業者企業食材.取扱終了日,'''') AS 新取扱終了日' +
					',M_企業食材.大分類CD,M_企業食材.中分類CD ' +
				'FROM ' +
					'M_業者企業食材 AS 新M_業者企業食材 RIGHT JOIN ' +
					'M_業者企業食材 RIGHT JOIN ' +
					'M_企業食材 ' +
					'ON ' +
						'		(M_業者企業食材.食材ID = M_企業食材.旧食材ID) ' +
						'AND 	(M_業者企業食材.企業CD	= M_企業食材.企業CD) ' +
					'ON ' +
						'		(新M_業者企業食材.食材ID = M_企業食材.新食材ID) ' +
						'AND 	(新M_業者企業食材.企業CD = M_企業食材.企業CD) ' +
				'WHERE ' +
					'((M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (M_業者企業食材.取扱終了日 >=''' + @chkDate + ''')) OR ' +
					'((新M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (新M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (新M_業者企業食材.取扱終了日 >=''' + @chkDate + '''))' +
			') AS VM_企業業態食材 ' +
			'ON 	(M_企業仕入先.仕入先CD = (CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
									''' THEN VM_企業業態食材.仕入先CD ' +
									' ELSE VM_企業業態食材.新仕入先CD END)) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_企業業態食材.企業CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_企業業態食材.企業食材CD)) ' +
			'INNER JOIN M_単位 ' +
			'ON 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate +
				''' THEN VM_企業業態食材.発注単位 ' +
				' ELSE VM_企業業態食材.新発注単位 END) = M_単位.単位CD) ' +
			'INNER JOIN M_業態発注分類 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD = M_業態発注分類.発注分類CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態発注分類.業態CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態発注分類.企業CD))' + 
			'INNER JOIN M_大分類 ' +
			'ON 	(VM_企業業態食材.大分類CD = M_大分類.大分類CD) ' +
			'AND (VM_企業業態食材.企業CD = M_大分類.企業CD)' +
			'INNER JOIN M_業態 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態.業態CD) ' +
			'AND (M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態.企業CD)' +
		'WHERE ' 
		
		IF (@intComType = 2)
			BEGIN
				SET @varSQL = @varSQL + 'M_企業仕入先.仕入先CD = ' + CONVERT(varchar,@ShiireCd)
				SET @varSQL = @varSQL + ' AND M_企業仕入先.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END
		ELSE
			BEGIN
				SET @varSQL = @varSQL + 'M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = ' + CONVERT(varchar,@TenpoCd)
			END

		
		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD in (' + @varHacchu + ')'
		END

	    ELSE
	    	BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 ( ' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日 ) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'CASE M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表改ﾍﾟｰｼﾞ有無 ' +
					'WHEN 0 THEN    right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) + ''000000000000''' +

					'ELSE		right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) ' +
						        '+ ''0000''' + 
						        '+ right(''00000000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD),8) ' +
				'END,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD,' +
				'M_業態.業態名称,' +
				''''',' +
				''''',' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD,' +
				'M_業態発注分類.発注分類名称,' +
				'M_企業仕入先.仕入先CD,' + 
				'M_企業仕入先.仕入先略称,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 1)	/* 食材コードなし → 規格 */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.規格 '
						SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新規格 END,'
					END
				ELSE					/* 食材コードあり → 食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN VM_企業業態食材.規格 IS NULL OR VM_企業業態食材.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN VM_企業業態食材.新規格 IS NULL OR VM_企業業態食材.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.新規格+''】'' END) END),'

						IF (@intCodePrn = 2)	/* 業者食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
								SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.業者食材CD'
								SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新業者食材CD END,'
							END
						ELSE					/* 企業食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材CD,'
							END
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'VM_企業業態食材.大分類CD,' +
				'M_大分類.大分類名称,' +
				'VM_企業業態食材.中分類CD,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱開始日 ELSE VM_企業業態食材.新取扱開始日 END,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱終了日 ELSE VM_企業業態食材.新取扱終了日 END ' +
		'FROM ' +
			'(((((M_業態ｵｰﾀﾞﾌﾞｯｸ INNER JOIN M_業態ｵｰﾀﾞﾌﾞｯｸ出力 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.業態CD) ' + 
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD)) ' +
			'INNER JOIN M_企業仕入先 ' +
			'ON	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_企業仕入先.企業CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD = M_企業仕入先.仕入先CD)) ' +
			'INNER JOIN (SELECT ' +
					'M_企業食材.企業CD,M_企業食材.企業食材CD' +
					',M_企業食材.企業食材名称,M_企業食材.新仕入先開始日' +
					',ISNULL(M_業者企業食材.業者CD,''0'') AS 仕入先CD' +
					',ISNULL(M_業者企業食材.業者食材CD,''0'') AS 業者食材CD' +
					',ISNULL(M_業者企業食材.業者食材名称,'' '') AS 業者食材名称' +
					',ISNULL(M_業者企業食材.規格,'' '') AS 規格' +
					',ISNULL(M_業者企業食材.発注単位,''0'') AS 発注単位' +
					',ISNULL(M_業者企業食材.取扱開始日,'''') AS 取扱開始日' +
					',ISNULL(M_業者企業食材.取扱終了日,'''') AS 取扱終了日' +
					',ISNULL(新M_業者企業食材.業者CD,''0'') AS 新仕入先CD' +
					',ISNULL(新M_業者企業食材.業者食材CD,''0'') AS 新業者食材CD' +
					',ISNULL(新M_業者企業食材.業者食材名称,'' '') AS 新業者食材名称' +
					',ISNULL(新M_業者企業食材.規格,'' '') AS 新規格' +
					',ISNULL(新M_業者企業食材.発注単位,''0'') AS 新発注単位 ' +
					',ISNULL(新M_業者企業食材.取扱開始日,'''') AS 新取扱開始日' +
					',ISNULL(新M_業者企業食材.取扱終了日,'''') AS 新取扱終了日' +
					',M_企業食材.大分類CD,M_企業食材.中分類CD ' +
				'FROM ' +
					'M_業者企業食材 AS 新M_業者企業食材 RIGHT JOIN ' +
					'M_業者企業食材 RIGHT JOIN ' +
					'M_企業食材 ' +
					'ON ' +
						'		(M_業者企業食材.食材ID = M_企業食材.旧食材ID) ' +
						'AND 	(M_業者企業食材.企業CD	= M_企業食材.企業CD) ' +
					'ON ' +
						'		(新M_業者企業食材.食材ID = M_企業食材.新食材ID) ' +
						'AND 	(新M_業者企業食材.企業CD = M_企業食材.企業CD) ' +
				'WHERE ' +
					'((M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (M_業者企業食材.取扱終了日 >=''' + @chkDate + ''')) OR ' +
					'((新M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (新M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (新M_業者企業食材.取扱終了日 >=''' + @chkDate + '''))' +
			') AS VM_企業業態食材 ' +
			'ON 	(M_企業仕入先.仕入先CD = (CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
									''' THEN VM_企業業態食材.仕入先CD ' +
									' ELSE VM_企業業態食材.新仕入先CD END)) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_企業業態食材.企業CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_企業業態食材.企業食材CD)) ' +
			'INNER JOIN M_単位 ' +
			'ON 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate +
				''' THEN VM_企業業態食材.発注単位 ' +
				' ELSE VM_企業業態食材.新発注単位 END) = M_単位.単位CD) ' +
			'INNER JOIN M_業態発注分類 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD = M_業態発注分類.発注分類CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態発注分類.業態CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態発注分類.企業CD))' + 
			'INNER JOIN M_大分類 ' +
			'ON 	(VM_企業業態食材.大分類CD = M_大分類.大分類CD) ' +
			'AND (VM_企業業態食材.企業CD = M_大分類.企業CD)' +
			'INNER JOIN M_業態 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態.業態CD) ' +
			'AND (M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態.企業CD)' +
		'WHERE ' 
		
		IF (@intComType = 2)
			BEGIN
				SET @varSQL = @varSQL + 'M_企業仕入先.仕入先CD = ' + CONVERT(varchar,@ShiireCd)
				SET @varSQL = @varSQL + ' AND M_企業仕入先.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END
		ELSE
			BEGIN
				SET @varSQL = @varSQL + 'M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = ' + CONVERT(varchar,@TenpoCd)
			END
		SET @varSQL = @varSQL + ' AND 	M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表出力有無 = 1'

		
		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD in (' + @varHacchu + ')'
		END
	    END
	ELSE
	    IF (@TenpoCd = 0)
		BEGIN
		/* 店舗 */
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 ( ' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'発注曜日1,' +
				'発注曜日2,' +
				'発注曜日3,' +
				'発注曜日4,' +
				'発注曜日5,' +
				'発注曜日6,' +
				'発注曜日7,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位, ' +
				'取扱開始日,' +
				'取扱終了日 ) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'CASE VM_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					'WHEN 0 THEN    right(''0000'' + CONVERT(varchar,ooo.店舗CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) + ''000000000000''' +
					'ELSE		right(''0000'' + CONVERT(varchar,ooo.店舗CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) ' +
						        '+ right(''0000'' + CONVERT(varchar,M_優先順位.優先順位),4) ' + 
						        '+ right(''00000000'' + CONVERT(varchar,VM_店舗仕入先選択.仕入先CD),8) ' +
				'END,' +
				'ooo.店舗CD,' +
				'M_店舗.店舗名称,' +
				'M_店舗.電話番号,' +
				'M_店舗.FAX番号,' +
				'ooo.発注分類CD,' +
				'M_発注分類.発注分類名称,' +
				'VM_店舗仕入先選択.仕入先CD,' + 
				'VM_企業仕入先.仕入先略称,' +
				'M_優先順位.優先順位,' +
				'CASE VM_配送店舗.納品日1 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日2 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日3 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日4 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日5 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日6 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日7 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'ooo.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 1)	/* 食材コードなし → 規格 */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN aaa.規格 '
						SET @varSQL = @varSQL + '     ELSE aaa.新規格 END,'
					END
				ELSE					/* 食材コードあり → 食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN aaa.規格 IS NULL OR aaa.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN aaa.新規格 IS NULL OR aaa.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.新規格+''】'' END) END),'

						IF (@intCodePrn = 2)	/* 業者食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
								SET @varSQL = @varSQL + '''   THEN aaa.業者食材CD'
								SET @varSQL = @varSQL + '     ELSE aaa.新業者食材CD END,'
							END
						ELSE					/* 企業食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'aaa.企業食材CD,'
							END
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'aaa.大分類CD,' +
				'M_大分類.大分類名称,' +
				'aaa.中分類CD,' +
				'ooo.優先順位,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱開始日 ELSE aaa.新取扱開始日 END,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱終了日 ELSE aaa.新取扱終了日 END ' +
		'FROM ' +

			'(SELECT * FROM VM_企業店舗食材 WHERE VM_企業店舗食材.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') aaa ' +
			'LEFT JOIN (SELECT * FROM M_ｵｰﾀﾞﾌﾞｯｸ WHERE M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') ooo ' +
			'ON 	(ooo.企業CD = aaa.企業CD) ' +
			'AND 	(ooo.店舗CD = aaa.店舗CD) ' +
			'AND 	(ooo.食材CD = aaa.企業食材CD) ' +
			'INNER JOIN (SELECT M_店舗仕入先選択.企業CD ,M_店舗仕入先選択.仕入先CD,M_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					',M_店舗仕入先選択.店舗CD FROM M_店舗仕入先選択 ' +
				'WHERE (M_店舗仕入先選択.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') AND (M_店舗仕入先選択.店舗CD = 0)' +
				'AND	(M_店舗仕入先選択.OB表出力有無 = 1)) AS VM_店舗仕入先選択 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = (CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END)) ' +
			'LEFT JOIN (SELECT 企業CD,店舗CD,仕入先CD,優先順位 FROM M_店舗仕入先選択 WHERE 企業CD=' + CONVERT(varchar,@KigyouCd) + ') AS M_優先順位 ' +
			'ON 	(aaa .企業CD = M_優先順位.企業CD) ' +
			'AND 	(aaa .店舗CD = M_優先順位.店舗CD) ' +
			'AND 	(VM_店舗仕入先選択 .仕入先CD = M_優先順位.仕入先CD) ' +
			'LEFT JOIN M_大分類 ' +
			'ON 	(aaa.大分類CD = M_大分類.大分類CD) ' +
			'AND 	(aaa.企業CD = M_大分類.企業CD) ' +
			'LEFT JOIN M_単位 ' +
			'ON 	(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.発注単位 ' +
				' ELSE aaa.新発注単位 END) = M_単位.単位CD ' +

			'LEFT JOIN VM_配送店舗 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = VM_配送店舗.仕入先CD) ' +
			'AND 	(ooo.店舗CD = VM_配送店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = VM_配送店舗.企業CD) ' +
			'LEFT JOIN VM_企業仕入先 ' +
			'ON 	(VM_配送店舗.仕入先CD = VM_企業仕入先.仕入先CD) ' +
			'AND	(VM_配送店舗.企業CD = VM_企業仕入先.企業CD) ' +

			'LEFT JOIN M_発注分類 ' +
			'ON 	(ooo.発注分類CD = M_発注分類.発注分類CD) ' +
			'AND 	(ooo.店舗CD = M_発注分類.店舗CD) ' +
			'AND 	(ooo.企業CD = M_発注分類.企業CD)' +
			'LEFT JOIN M_店舗 ' +
			'ON 	(ooo.店舗CD = M_店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = M_店舗.企業CD)' +    
		'WHERE '
		
		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + 'aaa.仕入先CD = ' + CONVERT(varchar,@ShiireCd) 
			SET @varSQL = @varSQL + ' AND aaa.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'ooo.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 ooo.店舗CD = ' + CONVERT(varchar,@TenpoCd)
			END

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  ooo.発注分類CD in (' + @varHacchu + ')'
		SET @varSQL = @varSQL + ' AND CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.取扱終了日 ' +
				' ELSE aaa.新取扱終了日 END >=''' + @chkDate + ''''

		END
	    ELSE
	    	BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 ( ' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'発注曜日1,' +
				'発注曜日2,' +
				'発注曜日3,' +
				'発注曜日4,' +
				'発注曜日5,' +
				'発注曜日6,' +
				'発注曜日7,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日 ) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'CASE VM_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					'WHEN 0 THEN    right(''0000'' + CONVERT(varchar,ooo.店舗CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) + ''000000000000''' +
					'ELSE		right(''0000'' + CONVERT(varchar,ooo.店舗CD),4) ' +
							'+ right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) ' +
						        '+ right(''0000'' + CONVERT(varchar,VM_店舗仕入先選択.優先順位),4) ' + 
						        '+ right(''00000000'' + CONVERT(varchar,VM_店舗仕入先選択.仕入先CD),8) ' +
				'END,' +
				'ooo.店舗CD,' +
				'M_店舗.店舗名称,' +
				'M_店舗.電話番号,' +
				'M_店舗.FAX番号,' +
				'ooo.発注分類CD,' +
				'M_発注分類.発注分類名称,' +
				'VM_店舗仕入先選択.仕入先CD,' + 
				'VM_企業仕入先.仕入先略称,' +
				'VM_店舗仕入先選択.優先順位,' +
				'CASE VM_配送店舗.納品日1 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日2 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日3 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日4 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日5 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日6 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'CASE VM_配送店舗.納品日7 ' +
					' WHEN 1 THEN ' + '''日''' +
					' WHEN 2 THEN ' + '''月''' +
					' WHEN 3 THEN ' + '''火'''+
					' WHEN 4 THEN ' + '''水''' +
					' WHEN 5 THEN ' + '''木''' +
					' WHEN 6 THEN ' + '''金''' +
					' WHEN 7 THEN ' + '''土''' +
					' ELSE '  + '''''' +		
				' END,' +
				'ooo.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 1)	/* 食材コードなし → 規格 */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN aaa.規格 '
						SET @varSQL = @varSQL + '     ELSE aaa.新規格 END,'
					END
				ELSE					/* 食材コードあり → 食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN aaa.規格 IS NULL OR aaa.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN aaa.新規格 IS NULL OR aaa.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.新規格+''】'' END) END),'

						IF (@intCodePrn = 2)	/* 業者食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
								SET @varSQL = @varSQL + '''   THEN aaa.業者食材CD'
								SET @varSQL = @varSQL + '     ELSE aaa.新業者食材CD END,'
							END
						ELSE					/* 企業食材コード */
							BEGIN
								SET @varSQL = @varSQL + 'aaa.企業食材CD,'
							END
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'aaa.大分類CD,' +
				'M_大分類.大分類名称,' +
				'aaa.中分類CD,' +
				'ooo.優先順位,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱開始日 ELSE aaa.新取扱開始日 END,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱終了日 ELSE aaa.新取扱終了日 END ' +
		'FROM ' +
			'(SELECT * FROM VM_企業店舗食材 WHERE VM_企業店舗食材.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') aaa ' +
			'LEFT JOIN (SELECT * FROM M_ｵｰﾀﾞﾌﾞｯｸ WHERE M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') ooo ' +
			'ON 	(ooo.企業CD = aaa.企業CD) ' +
			'AND 	(ooo.店舗CD = aaa.店舗CD) ' +
			'AND 	(ooo.食材CD = aaa.企業食材CD) ' +
			'INNER JOIN (SELECT M_店舗仕入先選択.企業CD ,M_店舗仕入先選択.仕入先CD,M_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					',M_店舗仕入先選択.優先順位,M_店舗仕入先選択.店舗CD FROM M_店舗仕入先選択 ' +
				'WHERE (M_店舗仕入先選択.店舗CD = ' + CONVERT(varchar,@TenpoCd) + ')' +
				'AND (M_店舗仕入先選択.企業CD = ' + CONVERT(varchar,@KigyouCd) + ')' +
				'AND	(M_店舗仕入先選択.OB表出力有無 = 1)) AS VM_店舗仕入先選択 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = (CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END)) ' +
			'LEFT JOIN M_大分類 ' +
			'ON 	(aaa.大分類CD = M_大分類.大分類CD) ' +
			'AND 	(aaa.企業CD = M_大分類.企業CD) ' +
			'LEFT JOIN M_単位 ' +
			'ON 	(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.発注単位 ' +
				' ELSE aaa.新発注単位 END) = M_単位.単位CD ' +

			'LEFT JOIN VM_配送店舗 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = VM_配送店舗.仕入先CD) ' +
			'AND 	(ooo.店舗CD = VM_配送店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = VM_配送店舗.企業CD) ' +
			'LEFT JOIN VM_企業仕入先 ' +
			'ON 	(VM_配送店舗.仕入先CD = VM_企業仕入先.仕入先CD) ' +
			'AND	(VM_配送店舗.企業CD = VM_企業仕入先.企業CD) ' +

			'LEFT JOIN M_発注分類 ' +
			'ON 	(ooo.発注分類CD = M_発注分類.発注分類CD) ' +
			'AND 	(ooo.店舗CD = M_発注分類.店舗CD) ' +
			'AND 	(ooo.企業CD = M_発注分類.企業CD)' +
			'LEFT JOIN M_店舗 ' +
			'ON 	(ooo.店舗CD = M_店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = M_店舗.企業CD)' +    
		'WHERE '
		
		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + 'aaa.仕入先CD = ' + CONVERT(varchar,@ShiireCd) 
			SET @varSQL = @varSQL + ' AND aaa.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'ooo.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 ooo.店舗CD = ' + CONVERT(varchar,@TenpoCd)
			END

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  ooo.発注分類CD in (' + @varHacchu + ')'
		SET @varSQL = @varSQL + ' AND CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.取扱終了日 ' +
				' ELSE aaa.新取扱終了日 END >=''' + @chkDate + ''''

		END
	

	EXEC(@varSQL)


END


ELSE

BEGIN

	/* プレビュー */
	IF (@intJyokenKbn = 1)
	    	BEGIN
		/* 業態 */
	    IF (@TenpoCd = 0)
		BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 (' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4)  + right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) ,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD,' +
				'M_業態.業態名称,' +
				''''',' +
				''''',' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD,' +
				'M_業態発注分類.発注分類名称,' +
				'M_企業仕入先.仕入先CD,' +
				'M_企業仕入先.仕入先略称,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 3)		/* 企業食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN VM_企業業態食材.規格 IS NULL OR VM_企業業態食材.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN VM_企業業態食材.新規格 IS NULL OR VM_企業業態食材.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.新規格+''】'' END) END),'
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材CD,'
					END
				ELSE						/* 食材コードなし・業者食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.規格 '
						SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新規格 END,'
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'VM_企業業態食材.大分類CD,' +
				'M_大分類.大分類名称,' +
				'VM_企業業態食材.中分類CD,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱開始日 ELSE VM_企業業態食材.新取扱開始日 END,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱終了日 ELSE VM_企業業態食材.新取扱終了日 END ' +
		'FROM ' +
			'(((M_業態ｵｰﾀﾞﾌﾞｯｸ ' +
			'INNER JOIN (SELECT ' +
					'M_企業食材.企業CD,M_企業食材.企業食材CD' +
					',M_企業食材.企業食材名称,M_企業食材.新仕入先開始日' +
					',ISNULL(M_業者企業食材.業者CD,''0'') AS 仕入先CD' +
					',ISNULL(M_業者企業食材.業者食材CD,''0'') AS 業者食材CD' +
					',ISNULL(M_業者企業食材.業者食材名称,'' '') AS 業者食材名称' +
					',ISNULL(M_業者企業食材.規格,'' '') AS 規格' +
					',ISNULL(M_業者企業食材.発注単位,''0'') AS 発注単位' +
					',ISNULL(M_業者企業食材.取扱開始日,'''') AS 取扱開始日' +
					',ISNULL(M_業者企業食材.取扱終了日,'''') AS 取扱終了日' +
					',ISNULL(新M_業者企業食材.業者CD,''0'') AS 新仕入先CD' +
					',ISNULL(新M_業者企業食材.業者食材CD,''0'') AS 新業者食材CD' +
					',ISNULL(新M_業者企業食材.業者食材名称,'' '') AS 新業者食材名称' +
					',ISNULL(新M_業者企業食材.規格,'' '') AS 新規格' +
					',ISNULL(新M_業者企業食材.発注単位,''0'') AS 新発注単位 ' +
					',ISNULL(新M_業者企業食材.取扱開始日,'''') AS 新取扱開始日' +
					',ISNULL(新M_業者企業食材.取扱終了日,'''') AS 新取扱終了日' +
					',M_企業食材.大分類CD,M_企業食材.中分類CD ' +
				'FROM ' +
					'M_業者企業食材 AS 新M_業者企業食材 RIGHT JOIN ' +
					'M_業者企業食材 RIGHT JOIN ' +
					'M_企業食材 ' +
					'ON ' +
						'		(M_業者企業食材.食材ID = M_企業食材.旧食材ID) ' +
						'AND 	(M_業者企業食材.企業CD	= M_企業食材.企業CD) ' +
					'ON ' +
						'		(新M_業者企業食材.食材ID = M_企業食材.新食材ID) ' +
						'AND 	(新M_業者企業食材.企業CD = M_企業食材.企業CD) ' +
				'WHERE ' +
					'((M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (M_業者企業食材.取扱終了日 >=''' + @chkDate + ''')) OR ' +
					'((新M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (新M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (新M_業者企業食材.取扱終了日 >=''' + @chkDate + '''))' +
				') AS VM_企業業態食材 ' +
			'ON 		(M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_企業業態食材.企業食材CD) ' +
				'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_企業業態食材.企業CD)) ' +
			'INNER JOIN M_単位 ' +
			'ON 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
					''' THEN VM_企業業態食材.発注単位 ' +
					'ELSE VM_企業業態食材.新発注単位 END) = M_単位.単位CD) ' +
			'INNER JOIN M_業態発注分類 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD = M_業態発注分類.発注分類CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態発注分類.業態CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態発注分類.企業CD)) ' +
			'INNER JOIN M_業態ｵｰﾀﾞﾌﾞｯｸ出力 ' +
			'ON 	((0 = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.業態CD) ' + 
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD) ' +
			'AND 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
					''' THEN VM_企業業態食材.仕入先CD ' +
					'ELSE VM_企業業態食材.新仕入先CD END) = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD) ' +
			'INNER JOIN M_大分類 ' +
			'ON 	(VM_企業業態食材.大分類CD = M_大分類.大分類CD) ' +
			'AND (VM_企業業態食材.企業CD = M_大分類.企業CD)' +
			'INNER JOIN M_業態 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態.業態CD) ' +
			'AND (M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態.企業CD)' +
			'INNER JOIN M_企業仕入先 ' +
			'ON	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_企業仕入先.企業CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD = M_企業仕入先.仕入先CD) ' +
		'WHERE ' 

		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
									''' THEN VM_企業業態食材.仕入先CD ' +
									' ELSE VM_企業業態食材.新仕入先CD END) = ' + CONVERT(varchar,@ShiireCd) 
			SET @varSQL = @varSQL + ' AND VM_企業業態食材.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = ' + CONVERT(varchar,@TenpoCd)
			END
		SET @varSQL = @varSQL + ' AND 	M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表出力有無 = 1'

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD in (' + @varHacchu + ')'

		END
	    ELSE
		BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 (' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD),4)  + right(''0000'' + CONVERT(varchar,M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD),4) ,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD,' +
				'M_業態.業態名称,' +
				''''',' +
				''''',' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD,' +
				'M_業態発注分類.発注分類名称,' +
				'M_企業仕入先.仕入先CD,' +
				'M_企業仕入先.仕入先略称,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 3)		/* 企業食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN VM_企業業態食材.規格 IS NULL OR VM_企業業態食材.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN VM_企業業態食材.新規格 IS NULL OR VM_企業業態食材.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+VM_企業業態食材.新規格+''】'' END) END),'
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材CD,'
					END
				ELSE						/* 食材コードなし・業者食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'VM_企業業態食材.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN VM_企業業態食材.規格 '
						SET @varSQL = @varSQL + '     ELSE VM_企業業態食材.新規格 END,'
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'VM_企業業態食材.大分類CD,' +
				'M_大分類.大分類名称,' +
				'VM_企業業態食材.中分類CD,' +
				'M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱開始日 ELSE VM_企業業態食材.新取扱開始日 END,' +
				'CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' +  @chkDate + ''' THEN VM_企業業態食材.取扱終了日 ELSE VM_企業業態食材.新取扱終了日 END ' +
		'FROM ' +
			'(((M_業態ｵｰﾀﾞﾌﾞｯｸ ' +
			'INNER JOIN (SELECT ' +
					'M_企業食材.企業CD,M_企業食材.企業食材CD' +
					',M_企業食材.企業食材名称,M_企業食材.新仕入先開始日' +
					',ISNULL(M_業者企業食材.業者CD,''0'') AS 仕入先CD' +
					',ISNULL(M_業者企業食材.業者食材CD,''0'') AS 業者食材CD' +
					',ISNULL(M_業者企業食材.業者食材名称,'' '') AS 業者食材名称' +
					',ISNULL(M_業者企業食材.規格,'' '') AS 規格' +
					',ISNULL(M_業者企業食材.発注単位,''0'') AS 発注単位' +
					',ISNULL(M_業者企業食材.取扱開始日,'''') AS 取扱開始日' +
					',ISNULL(M_業者企業食材.取扱終了日,'''') AS 取扱終了日' +
					',ISNULL(新M_業者企業食材.業者CD,''0'') AS 新仕入先CD' +
					',ISNULL(新M_業者企業食材.業者食材CD,''0'') AS 新業者食材CD' +
					',ISNULL(新M_業者企業食材.業者食材名称,'' '') AS 新業者食材名称' +
					',ISNULL(新M_業者企業食材.規格,'' '') AS 新規格' +
					',ISNULL(新M_業者企業食材.発注単位,''0'') AS 新発注単位 ' +
					',ISNULL(新M_業者企業食材.取扱開始日,'''') AS 新取扱開始日' +
					',ISNULL(新M_業者企業食材.取扱終了日,'''') AS 新取扱終了日' +
					',M_企業食材.大分類CD,M_企業食材.中分類CD ' +
				'FROM ' +
					'M_業者企業食材 AS 新M_業者企業食材 RIGHT JOIN ' +
					'M_業者企業食材 RIGHT JOIN ' +
					'M_企業食材 ' +
					'ON ' +
						'		(M_業者企業食材.食材ID = M_企業食材.旧食材ID) ' +
						'AND 	(M_業者企業食材.企業CD	= M_企業食材.企業CD) ' +
					'ON ' +
						'		(新M_業者企業食材.食材ID = M_企業食材.新食材ID) ' +
						'AND 	(新M_業者企業食材.企業CD = M_企業食材.企業CD) ' +
				'WHERE ' +
					'((M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (M_業者企業食材.取扱終了日 >=''' + @chkDate + ''')) OR ' +
					'((新M_業者企業食材.業者食材CD IS NOT NULL) AND' +
					' (新M_業者企業食材.業者食材名称 IS NOT NULL) AND ' +
					' (新M_業者企業食材.取扱終了日 >=''' + @chkDate + '''))' +
				') AS VM_企業業態食材 ' +
			'ON 		(M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_企業業態食材.企業食材CD) ' +
				'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_企業業態食材.企業CD)) ' +
			'INNER JOIN M_単位 ' +
			'ON 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
					''' THEN VM_企業業態食材.発注単位 ' +
					'ELSE VM_企業業態食材.新発注単位 END) = M_単位.単位CD) ' +
			'INNER JOIN M_業態発注分類 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD = M_業態発注分類.発注分類CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態発注分類.業態CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態発注分類.企業CD)) ' +
			'INNER JOIN M_業態ｵｰﾀﾞﾌﾞｯｸ出力 ' +
			'ON 	((M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.業態CD) ' + 
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD) ' +
			'AND 	(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
					''' THEN VM_企業業態食材.仕入先CD ' +
					'ELSE VM_企業業態食材.新仕入先CD END) = M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD) ' +
			'INNER JOIN M_大分類 ' +
			'ON 	(VM_企業業態食材.大分類CD = M_大分類.大分類CD) ' +
			'AND (VM_企業業態食材.企業CD = M_大分類.企業CD)' +
			'INNER JOIN M_業態 ' +
			'ON 	(M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_業態.業態CD) ' +
			'AND (M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_業態.企業CD)' +
			'INNER JOIN M_企業仕入先 ' +
			'ON	(M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_企業仕入先.企業CD) ' +
			'AND 	(M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD = M_企業仕入先.仕入先CD) ' +
		'WHERE ' 

		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + '(CASE WHEN VM_企業業態食材.新仕入先開始日 > ''' + @chkDate +
									''' THEN VM_企業業態食材.仕入先CD ' +
									' ELSE VM_企業業態食材.新仕入先CD END) = ' + CONVERT(varchar,@ShiireCd) 
			SET @varSQL = @varSQL + ' AND VM_企業業態食材.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) 
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = ' + CONVERT(varchar,@TenpoCd)
			END
		SET @varSQL = @varSQL + ' AND 	M_業態ｵｰﾀﾞﾌﾞｯｸ出力.OB表出力有無 = 1'

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD in (' + @varHacchu + ')'

		END
	    END
	ELSE
	    IF (@TenpoCd = 0)
		BEGIN
		/* 店舗 */
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 (' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
			    '取扱終了日) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'right(''0000'' + CONVERT(varchar,ooo.店舗CD),4)  + right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) ,' +
				'ooo.店舗CD,' +
				'M_店舗.店舗名称,' +
				'M_店舗.電話番号,' +
				'M_店舗.FAX番号,' +
				'ooo.発注分類CD,' +
				'M_発注分類.発注分類名称,' +
				'0,' + 
				''''',' +
				'0,' +
				'ooo.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 3)		/* 企業食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN aaa.規格 IS NULL OR aaa.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN aaa.新規格 IS NULL OR aaa.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.新規格+''】'' END) END),'
						SET @varSQL = @varSQL + 'aaa.企業食材CD,'
					END
				ELSE						/* 食材コードなし・業者食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN aaa.規格 '
						SET @varSQL = @varSQL + '     ELSE aaa.新規格 END,'
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'aaa.大分類CD,' +
				'M_大分類.大分類名称,' +
				'aaa.中分類CD,' +
				'ooo.優先順位,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱開始日 ELSE aaa.新取扱開始日 END,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱終了日 ELSE aaa.新取扱終了日 END ' +
		'FROM ' +

			'(SELECT * FROM VM_企業店舗食材 WHERE VM_企業店舗食材.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') aaa ' +
			'LEFT JOIN (SELECT * FROM M_ｵｰﾀﾞﾌﾞｯｸ WHERE M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') ooo ' +
			'ON 	(ooo.企業CD = aaa.企業CD) ' +
			'AND 	(ooo.店舗CD = aaa.店舗CD) ' +
			'AND 	(ooo.食材CD = aaa.企業食材CD) ' +
			'INNER JOIN (SELECT M_店舗仕入先選択.企業CD ,M_店舗仕入先選択.仕入先CD,M_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					',M_店舗仕入先選択.優先順位,M_店舗仕入先選択.店舗CD FROM M_店舗仕入先選択 ' +
				'WHERE (M_店舗仕入先選択.店舗CD = 0)' +
				'AND (M_店舗仕入先選択.企業CD = ' + CONVERT(varchar,@KigyouCd) + ')' +
				'AND	(M_店舗仕入先選択.OB表出力有無 = 1)) AS VM_店舗仕入先選択 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = (CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END)) ' +
			'LEFT JOIN M_大分類 ' +
			'ON 	(aaa.大分類CD = M_大分類.大分類CD) ' +
			'AND 	(aaa.企業CD = M_大分類.企業CD) ' +
			'LEFT JOIN M_単位 ' +
			'ON 	(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.発注単位 ' +
				' ELSE aaa.新発注単位 END) = M_単位.単位CD ' +
			'LEFT JOIN M_発注分類 ' +
			'ON 	(ooo.発注分類CD = M_発注分類.発注分類CD) ' +
			'AND 	(ooo.店舗CD = M_発注分類.店舗CD) ' +
			'AND 	(ooo.企業CD = M_発注分類.企業CD)' +
			'LEFT JOIN M_店舗 ' +
			'ON 	(ooo.店舗CD = M_店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = M_店舗.企業CD)' +    


		'WHERE '

		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END) = ' + CONVERT(varchar,@ShiireCd)
			SET @varSQL = @varSQL + ' AND aaa.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'ooo.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 ooo.店舗CD = ' + CONVERT(varchar,@TenpoCd)
			END

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  ooo.発注分類CD in (' + @varHacchu + ')'
		SET @varSQL = @varSQL + ' AND CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.取扱終了日 ' +
				' ELSE aaa.新取扱終了日 END >=''' + @chkDate + ''''

		END

	    ELSE
		BEGIN
		SET @varSQL =
		'INSERT INTO WM_ｵｰﾀﾞﾌﾞｯｸ作成 (' +
				'SESSIONID,' +
				'作成日時,' +
				'改ページCD,' +
				'店舗CD,' +
				'店舗名称,' +
				'店舗TEL,' +
				'店舗FAX,' +
				'発注分類CD,' +
				'発注分類名称,' +
				'仕入先CD,' +
				'仕入先名称,' +
				'優先順位,' +
				'食材CD,' +
				'商品名称,' +
				'規格,' +
				'発注単位,' +
				'大分類CD,' +
				'大分類名称,' +
				'中分類CD,' +
				'食材優先順位,' +
				'取扱開始日,' +
				'取扱終了日) ' +
		'SELECT ''' +
				@SessionID + ''',''' +
				@SysDate + ''',' +
				'right(''0000'' + CONVERT(varchar,ooo.店舗CD),4)  + right(''0000'' + CONVERT(varchar,ooo.発注分類CD),4) ,' +
				'ooo.店舗CD,' +
				'M_店舗.店舗名称,' +
				'M_店舗.電話番号,' +
				'M_店舗.FAX番号,' +
				'ooo.発注分類CD,' +
				'M_発注分類.発注分類名称,' +
				'0,' + 
				''''',' +
				'0,' +
				'ooo.食材CD,'

				/* 規格項目へのデータ格納 */
				IF (@intCodePrn = 3)		/* 企業食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称+'
						SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''    THEN (CASE WHEN aaa.規格 IS NULL OR aaa.規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.規格+''】'' END) '
						SET @varSQL = @varSQL + '      ELSE (CASE WHEN aaa.新規格 IS NULL OR aaa.新規格='''' THEN '''' '
						SET @varSQL = @varSQL + '            ELSE ''【''+aaa.新規格+''】'' END) END),'
						SET @varSQL = @varSQL + 'aaa.企業食材CD,'
					END
				ELSE						/* 食材コードなし・業者食材コード */
					BEGIN
						SET @varSQL = @varSQL + 'aaa.企業食材名称,'
						SET @varSQL = @varSQL + 'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate
						SET @varSQL = @varSQL + '''   THEN aaa.規格 '
						SET @varSQL = @varSQL + '     ELSE aaa.新規格 END,'
					END

		SET @varSQL = @varSQL + 
				'M_単位.単位名称,' +
				'aaa.大分類CD,' +
				'M_大分類.大分類名称,' +
				'aaa.中分類CD,' +
				'ooo.優先順位, ' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱開始日 ELSE aaa.新取扱開始日 END,' +
				'CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate + ''' THEN aaa.取扱終了日 ELSE aaa.新取扱終了日 END ' +
		'FROM ' +

			'(SELECT * FROM VM_企業店舗食材 WHERE VM_企業店舗食材.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') aaa ' +
			'LEFT JOIN (SELECT * FROM M_ｵｰﾀﾞﾌﾞｯｸ WHERE M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = ' + CONVERT(varchar,@KigyouCd) + ') ooo ' +
			'ON 	(ooo.企業CD = aaa.企業CD) ' +
			'AND 	(ooo.店舗CD = aaa.店舗CD) ' +
			'AND 	(ooo.食材CD = aaa.企業食材CD) ' +
			'INNER JOIN (SELECT M_店舗仕入先選択.企業CD ,M_店舗仕入先選択.仕入先CD,M_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無 ' +
					',M_店舗仕入先選択.優先順位,M_店舗仕入先選択.店舗CD FROM M_店舗仕入先選択 ' +
				'WHERE (M_店舗仕入先選択.店舗CD = ' + CONVERT(varchar,@TenpoCd) + ')' +
				'AND (M_店舗仕入先選択.企業CD = ' + CONVERT(varchar,@KigyouCd) + ')' +
				'AND	(M_店舗仕入先選択.OB表出力有無 = 1)) AS VM_店舗仕入先選択 ' +
			'ON 	(VM_店舗仕入先選択.仕入先CD = (CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END)) ' +
			'LEFT JOIN M_大分類 ' +
			'ON 	(aaa.大分類CD = M_大分類.大分類CD) ' +
			'AND 	(aaa.企業CD = M_大分類.企業CD) ' +
			'LEFT JOIN M_単位 ' +
			'ON 	(CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.発注単位 ' +
				' ELSE aaa.新発注単位 END) = M_単位.単位CD ' +
			'LEFT JOIN M_発注分類 ' +
			'ON 	(ooo.発注分類CD = M_発注分類.発注分類CD) ' +
			'AND 	(ooo.店舗CD = M_発注分類.店舗CD) ' +
			'AND 	(ooo.企業CD = M_発注分類.企業CD)' +
			'LEFT JOIN M_店舗 ' +
			'ON 	(ooo.店舗CD = M_店舗.店舗CD) ' +
			'AND 	(ooo.企業CD = M_店舗.企業CD)' +    


		'WHERE '

		IF (@intComType = 2)
			BEGIN
			SET @varSQL = @varSQL + '(CASE WHEN aaa.新仕入先開始日 > ''' + @chkDate +
									''' THEN aaa.仕入先CD ' +
									' ELSE aaa.新仕入先CD END) = ' + CONVERT(varchar,@ShiireCd)
			SET @varSQL = @varSQL + ' AND aaa.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END
		ELSE
			BEGIN
			SET @varSQL = @varSQL + 'ooo.企業CD = ' + CONVERT(varchar,@KigyouCd)
			END

		IF (@TenpoCd <> 0)
			BEGIN
			SET @varSQL = @varSQL + ' AND 	 ooo.店舗CD = ' + CONVERT(varchar,@TenpoCd)
			END

		IF (@varSelHacchu <>'0')
			SET @varSQL = @varSQL + ' AND  ooo.発注分類CD in (' + @varHacchu + ')'
		SET @varSQL = @varSQL + ' AND CASE WHEN aaa.新仕入先開始日 > ''' +  @chkDate +
				''' THEN aaa.取扱終了日 ' +
				' ELSE aaa.新取扱終了日 END >=''' + @chkDate + ''''

		END


	EXEC(@varSQL)






END






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

