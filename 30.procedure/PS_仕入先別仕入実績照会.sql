if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_仕入先別仕入実績照会]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_仕入先別仕入実績照会]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PS_仕入先別仕入実績照会
//  版数	: 001
//  機能概要: WS_仕入先仕入高順位作成
//  引数	: 
//  戻り値	:
//  備考	:
//  更新履歴: 2001/04/02 Ver 001 by 田中
//			: 2001/04/17 Ver 002 by 田中  選択店舗CD・選択店舗データ件数を追加
//			: Rev 1.1.2 2002/04/17 店舗・地区ＣＤ合計桁数変更対応 By J.Yamaguchi
//			: Rev 3.10.24 2003/10/24 部門対応 By yamamura
//			: Rev 4.6.22 2004/06/22 税表示の変更対応 By yamamura
//			: Ver 6.6.30 2006/06/30 自社仕入先CDを選択できるように変更 by T.Yoshimura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


CREATE        PROCEDURE PS_仕入先別仕入実績照会
		@KigyoCd numeric(8,0),		/* 企業CD */
		@SessionID varchar(20),		/* SESSIONID */
		@SystemDate varchar(19),	/* システム日付 */
		@SelectTani numeric(1,0),	/* 出力単位 【地区：0  業態：1】 */
		@MeisaiTani numeric(1,0),	/* 明細単位 【店舗：0  部門：1 店舗/部門:2】 */
		@ShiireFrom varchar(10),	/* 仕入日From */
		@ShiireTo varchar(10),		/* 仕入日To */
		@TenpoKbn numeric(1,0),		/* 店舗区分 【本部：3  店舗：3以外】 */
		@SelectData varchar(5000),	/* 選択店舗CD */
		@DataCnt numeric(3,0),		/* 選択店舗データ件数 */
		@ChikuKei numeric(1,0),		/* 地区計表示区分 */
		@Gokei numeric(1,0),		/* 総合計表示区分 */
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
		@HyoujiCd numeric(1,0)		/* 優先出力コード【仕入先コード：0  自社仕入先コード：1】*/
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END

AS

SET NoCount ON

/********************/
/*      定義        */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd numeric(8,0)		/* ファイル存在チェック用CD */

/* エラーコード */
DECLARE @intError int

-- 実行SQL文字列
DECLARE @agstrQuery			varchar(50)	--SQL文字列
DECLARE @agstrQueryB_BK		varchar(8000)	--SQL文字列(BK_仕入伝票取得用)
DECLARE @agstrQueryB_S		varchar(8000)	--SQL文字列(S_仕入伝票取得用)
DECLARE @agstrQuery_BK		varchar(8000)	--SQL文字列(BK_仕入伝票取得用)
DECLARE @agstrQuery_S		varchar(8000)	--SQL文字列(S_仕入伝票取得用)
DECLARE @agstrQuery_BK_ST	varchar(8000)	--SQL文字列(BK_仕入伝票取得用)
DECLARE @agstrQuery_S_ST	varchar(8000)	--SQL文字列(S_仕入伝票取得用)
DECLARE @agstrQuery_BK_T	varchar(8000)	--SQL文字列(BK_仕入伝票取得用)
DECLARE @agstrQuery_S_T		varchar(8000)	--SQL文字列(S_仕入伝票取得用)

/********************/
/*      処理        */
/********************/

/* トランザクション */
BEGIN TRANSACTION	

	SET @SelectData = replace(@SelectData,'.',',')

	SET @agstrQuery = 'INSERT INTO WS_仕入先仕入高順位 '
	
	--部門データ取得
	IF @MeisaiTani<>0 AND @MeisaiTani<>3
	BEGIN
		SET @agstrQueryB_BK = ''
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'SELECT '
		SET	@agstrQueryB_BK = @agstrQueryB_BK + 	CONVERT(VARCHAR,@KigyoCd) + ','
		SET	@agstrQueryB_BK = @agstrQueryB_BK + 	@SessionID + ','
		SET	@agstrQueryB_BK = @agstrQueryB_BK + '''' +	@SystemDate + ''','
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.店舗CD,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_店舗.店舗名称,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.部門CD,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'ISNULL(M_部門.部門名称,''''),'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
		if @HyoujiCd = 1 -- 自社仕入先コードを使用
			SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE M_企業仕入先.自社仕入先CD WHEN '''' THEN CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD) ELSE ISNULL(M_企業仕入先.自社仕入先CD,CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD)) END,'
		else
			SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.仕入先CD,' -- ASPIT仕入先CD
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_企業仕入先.仕入先略称,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'COUNT(BK_仕入伝票HF.仕入先CD) AS 件数,'

	-- 本部単価使用
		if @TenpoKbn = 3
			begin
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END) AS 合計金額,'
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE WHEN M_企業仕入先.消費税計算区分<>1 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END AS 消費税金額,'
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END)  + '
				SET @agstrQueryB_BK = @agstrQueryB_BK + '(CASE WHEN M_企業仕入先.消費税計算区分<>1 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END) AS 税込仕入金額 '
			end
		else
			begin
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END) AS 合計金額,'
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE WHEN M_企業仕入先.消費税計算区分<>1 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 消費税金額,'
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END)  + '
				SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE WHEN M_企業仕入先.消費税計算区分<>1 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 税込仕入金額 '
			end

		SET @agstrQueryB_BK = @agstrQueryB_BK + ',M_企業仕入先.消費税計算区分 '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'FROM '
		SET @agstrQueryB_BK = @agstrQueryB_BK + '(SELECT * FROM BK_仕入伝票HF WHERE '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

		if @SelectData <> '0'
			SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
		
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'UNION ALL '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'SELECT * FROM S_仕入伝票HF WHERE '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'S_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '
		
		if @SelectData <> '0'
			SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND S_仕入伝票HF.店舗CD IN (' + @SelectData + ') '

		SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND 	S_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''') AS BK_仕入伝票HF '

		SET @agstrQueryB_BK = @agstrQueryB_BK + 'INNER JOIN M_店舗 ON BK_仕入伝票HF.企業CD = M_店舗.企業CD AND BK_仕入伝票HF.店舗CD = M_店舗.店舗CD '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'LEFT JOIN M_部門 ON BK_仕入伝票HF.企業CD = M_部門.企業CD AND BK_仕入伝票HF.店舗CD = M_部門.店舗CD AND BK_仕入伝票HF.部門CD = M_部門.部門CD '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'INNER JOIN M_地区 ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'INNER JOIN M_業態 ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'INNER JOIN M_企業仕入先 ON BK_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND BK_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'WHERE '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

		if @SelectData <> '0'
			SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
		
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'AND ((M_企業仕入先.消費税計算区分=1 AND BK_仕入伝票HF.伝票区分=2) OR BK_仕入伝票HF.伝票区分<>2) '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'GROUP BY '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.企業CD,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.店舗CD, '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_店舗.店舗名称, '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.部門CD, '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_部門.部門名称, '
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_企業仕入先.自社仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_企業仕入先.仕入先略称,'
		SET @agstrQueryB_BK = @agstrQueryB_BK + 'M_企業仕入先.消費税計算区分 '
		

		execute(@agstrQuery + @agstrQueryB_BK)
		
		IF @@error <> 0
			BEGIN
			SET @intError=200
			GOTO ERROR_ROLLBACK
			END
	END

	--店舗データ取得
	IF @MeisaiTani<>1 AND @MeisaiTani<>3
	BEGIN
		SET @agstrQuery_BK = 'SELECT '
		SET	@agstrQuery_BK = @agstrQuery_BK + 	CONVERT(VARCHAR,@KigyoCd) + ','
		SET	@agstrQuery_BK = @agstrQuery_BK + 	@SessionID + ','
		SET	@agstrQuery_BK = @agstrQuery_BK + '''' +	@SystemDate + ''','
		SET @agstrQuery_BK = @agstrQuery_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.店舗CD,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_店舗.店舗名称,'
		SET @agstrQuery_BK = @agstrQuery_BK + '99999,'
		SET @agstrQuery_BK = @agstrQuery_BK + ''''','
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
		if @HyoujiCd = 1 -- 自社仕入先コードを使用
			SET @agstrQuery_BK = @agstrQuery_BK + 'CASE M_企業仕入先.自社仕入先CD WHEN '''' THEN CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD) ELSE ISNULL(M_企業仕入先.自社仕入先CD,CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD)) END,'
		else
			SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.仕入先CD,' -- ASPIT仕入先CD
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_企業仕入先.仕入先略称,'	
		SET @agstrQuery_BK = @agstrQuery_BK + 'COUNT(BK_仕入伝票HF.仕入先CD) AS 件数,'

	-- 本部単価使用
		if @TenpoKbn = 3
			begin
				SET @agstrQuery_BK = @agstrQuery_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END) AS 合計金額,'
				SET @agstrQuery_BK = @agstrQuery_BK + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END AS 消費税金額,'
				SET @agstrQuery_BK = @agstrQuery_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END)  + '
				SET @agstrQuery_BK = @agstrQuery_BK + '(CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END) AS 税込仕入金額 '
			end
		else
			begin
				SET @agstrQuery_BK = @agstrQuery_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END) AS 合計金額,'
				SET @agstrQuery_BK = @agstrQuery_BK + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 消費税金額,'
				SET @agstrQuery_BK = @agstrQuery_BK + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END)  + '
				SET @agstrQuery_BK = @agstrQuery_BK + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 税込仕入金額 '
			end

		SET @agstrQuery_BK = @agstrQuery_BK + ',M_企業仕入先.消費税計算区分 '
		SET @agstrQuery_BK = @agstrQuery_BK + 'FROM '
		SET @agstrQuery_BK = @agstrQuery_BK + '(SELECT * FROM BK_仕入伝票HF WHERE '
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

		if @SelectData <> '0'
			SET @agstrQuery_BK = @agstrQuery_BK + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
		
		SET @agstrQuery_BK = @agstrQuery_BK + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
		SET @agstrQuery_BK = @agstrQuery_BK + 'UNION ALL '
		SET @agstrQuery_BK = @agstrQuery_BK + 'SELECT * FROM S_仕入伝票HF WHERE '
		SET @agstrQuery_BK = @agstrQuery_BK + 'S_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '
		
		if @SelectData <> '0'
			SET @agstrQuery_BK = @agstrQuery_BK + 'AND S_仕入伝票HF.店舗CD IN (' + @SelectData + ') '

		SET @agstrQuery_BK = @agstrQuery_BK + 'AND 	S_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''') AS BK_仕入伝票HF '
		SET @agstrQuery_BK = @agstrQuery_BK + 'INNER JOIN M_店舗 ON BK_仕入伝票HF.企業CD = M_店舗.企業CD AND BK_仕入伝票HF.店舗CD = M_店舗.店舗CD '
		SET @agstrQuery_BK = @agstrQuery_BK + 'LEFT JOIN M_部門 ON BK_仕入伝票HF.企業CD = M_部門.企業CD AND BK_仕入伝票HF.店舗CD = M_部門.店舗CD AND BK_仕入伝票HF.部門CD = M_部門.部門CD '
		SET @agstrQuery_BK = @agstrQuery_BK + 'INNER JOIN M_地区 ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD '
		SET @agstrQuery_BK = @agstrQuery_BK + 'INNER JOIN M_業態 ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD '
		SET @agstrQuery_BK = @agstrQuery_BK + 'INNER JOIN M_企業仕入先 ON BK_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND BK_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD '
		SET @agstrQuery_BK = @agstrQuery_BK + 'WHERE '
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

		if @SelectData <> '0'
			SET @agstrQuery_BK = @agstrQuery_BK + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
		
		SET @agstrQuery_BK = @agstrQuery_BK + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
		SET @agstrQuery_BK = @agstrQuery_BK + 'AND ((M_企業仕入先.消費税計算区分<>0 AND BK_仕入伝票HF.伝票区分=2) OR BK_仕入伝票HF.伝票区分<>2) '
		SET @agstrQuery_BK = @agstrQuery_BK + 'GROUP BY '
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.企業CD,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.店舗CD, '
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_店舗.店舗名称, '
		SET @agstrQuery_BK = @agstrQuery_BK + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_企業仕入先.自社仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_企業仕入先.仕入先略称,'
		SET @agstrQuery_BK = @agstrQuery_BK + 'M_企業仕入先.消費税計算区分 '
			
		execute(@agstrQuery + @agstrQuery_BK )
		
		IF @@error <> 0
			BEGIN
			SET @intError=300
			GOTO ERROR_ROLLBACK
			END
	END

--**************************************************************
-- 合計用明細作成
--**************************************************************
--	if CHARINDEX(',',@SelectData) <> 0 or @SelectData = 0
	IF @ChikuKei=0
		begin
			SET @agstrQuery_BK_ST = 'SELECT '
			SET	@agstrQuery_BK_ST = @agstrQuery_BK_ST + 	CONVERT(VARCHAR,@KigyoCd) + ','
			SET	@agstrQuery_BK_ST = @agstrQuery_BK_ST + 	@SessionID + ','
			SET	@agstrQuery_BK_ST = @agstrQuery_BK_ST + '''' +	@SystemDate + ''','
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + '99999,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN ''地区合計'' ELSE ''業態合計'' END,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + '99999,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + ''''','
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
			if @HyoujiCd = 1 -- 自社仕入先コードを使用
				SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE M_企業仕入先.自社仕入先CD WHEN '''' THEN CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD) ELSE ISNULL(M_企業仕入先.自社仕入先CD,CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD)) END,'
			else
				SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.仕入先CD,' -- ASPIT仕入先CD
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'M_企業仕入先.仕入先略称,'	
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'COUNT(BK_仕入伝票HF.仕入先CD) AS 件数,'

			if @tenpokbn = 3
				begin
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END) AS 合計金額,'
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END AS 消費税金額,'
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END)  + '
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + '(CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) END) AS 税込仕入金額 '
				end
			else
				begin
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END) AS 合計金額,'
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 消費税金額,'
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END)  + '
					SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE WHEN M_企業仕入先.消費税計算区分=0 THEN 0 ELSE SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) END AS 税込仕入金額 '
				end

			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + ',M_企業仕入先.消費税計算区分 '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'FROM '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + '(SELECT * FROM BK_仕入伝票HF WHERE '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

			if @SelectData <> '0'
				SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
			
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'UNION ALL '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'SELECT * FROM S_仕入伝票HF WHERE '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'S_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '
			
			if @SelectData <> '0'
				SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND S_仕入伝票HF.店舗CD IN (' + @SelectData + ') '

			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND 	S_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''') AS BK_仕入伝票HF '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'INNER JOIN M_店舗 ON BK_仕入伝票HF.企業CD = M_店舗.企業CD AND BK_仕入伝票HF.店舗CD = M_店舗.店舗CD '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'INNER JOIN M_地区 ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'INNER JOIN M_業態 ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'INNER JOIN M_企業仕入先 ON BK_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND BK_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'WHERE '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

			if @SelectData <> '0'
				SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
			
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'AND ((M_企業仕入先.消費税計算区分<>0 AND BK_仕入伝票HF.伝票区分=2) OR BK_仕入伝票HF.伝票区分<>2) '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'GROUP BY '
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.企業CD,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_店舗.地区CD ELSE M_店舗.業態CD END,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'CASE ' + CONVERT(VARCHAR,@SelectTani) + ' WHEN 0 THEN M_地区.地区名称 ELSE M_業態.業態名称 END,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'M_企業仕入先.自社仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'M_企業仕入先.仕入先略称,'
			SET @agstrQuery_BK_ST = @agstrQuery_BK_ST + 'M_企業仕入先.消費税計算区分 '
				

			execute(@agstrQuery + @agstrQuery_BK_ST)
			
			IF @@error <> 0
				BEGIN
				SET @intError=400
				GOTO ERROR_ROLLBACK
				END
	end
	IF @Gokei=0
	begin
--**************************************************************
-- 総合計用明細作成
--**************************************************************
			SET @agstrQuery_BK_T = 'SELECT '
			SET	@agstrQuery_BK_T = @agstrQuery_BK_T + 	CONVERT(VARCHAR,@KigyoCd) + ','
			SET	@agstrQuery_BK_T = @agstrQuery_BK_T + 	@SessionID + ','
			SET	@agstrQuery_BK_T = @agstrQuery_BK_T + '''' +	@SystemDate + ''','
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + '99999,'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + '''総合計'','
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + '99999,'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + '''総合計'','
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + '99999,'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + ''''','
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
			if @HyoujiCd = 1 -- 自社仕入先コードを使用
				SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'CASE M_企業仕入先.自社仕入先CD WHEN '''' THEN CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD) ELSE ISNULL(M_企業仕入先.自社仕入先CD,CONVERT(VARCHAR,BK_仕入伝票HF.仕入先CD)) END,'
			else
				SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.仕入先CD,' -- ASPIT仕入先CD
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'M_企業仕入先.仕入先略称,'	
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'COUNT(BK_仕入伝票HF.仕入先CD) AS 件数,'

			if @tenpokbn = 3
				begin
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END) AS 合計金額,'
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) AS 消費税金額,'
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票合計金額 ELSE BK_仕入伝票HF.伝票合計金額 END)  + '
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.伝票外税消費税金額 ELSE BK_仕入伝票HF.伝票外税消費税金額 END) AS 税込仕入金額 '
				end
			else
				begin
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END) AS 合計金額,'
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) AS 消費税金額,'
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票合計金額 ELSE BK_仕入伝票HF.店舗伝票合計金額 END)  + '
					SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SUM(CASE BK_仕入伝票HF.伝票区分 WHEN 1 THEN -BK_仕入伝票HF.店舗伝票外税消費税金額 ELSE BK_仕入伝票HF.店舗伝票外税消費税金額 END) AS 税込仕入金額 '
				end

		
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + ',M_企業仕入先.消費税計算区分 '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'FROM '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + '(SELECT * FROM BK_仕入伝票HF WHERE '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

		if @SelectData <> '0'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
		
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'UNION ALL '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'SELECT * FROM S_仕入伝票HF WHERE '
		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'S_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '
		
		if @SelectData <> '0'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND S_仕入伝票HF.店舗CD IN (' + @SelectData + ') '

		SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND 	S_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''') AS BK_仕入伝票HF '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'INNER JOIN M_店舗 ON BK_仕入伝票HF.企業CD = M_店舗.企業CD AND BK_仕入伝票HF.店舗CD = M_店舗.店舗CD '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'INNER JOIN M_地区 ON M_店舗.企業CD = M_地区.企業CD AND M_店舗.地区CD = M_地区.地区CD '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'INNER JOIN M_業態 ON M_店舗.企業CD = M_業態.企業CD AND M_店舗.業態CD = M_業態.業態CD '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'INNER JOIN M_企業仕入先 ON BK_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND BK_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'WHERE '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.企業CD = ' + CONVERT(VARCHAR,@KigyoCd) + ' '

			if @SelectData <> '0'
				SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND	BK_仕入伝票HF.店舗CD IN (' + @SelectData + ') '
			
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'AND 	BK_仕入伝票HF.精算仕入日 BETWEEN ''' + CONVERT(VARCHAR,@ShiireFrom) + ''' AND ''' + CONVERT(VARCHAR,@ShiireTo) + ''' '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'GROUP BY '
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.企業CD,'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'BK_仕入伝票HF.仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----BEGIN
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'M_企業仕入先.自社仕入先CD,'
-- 2006/06/30 Ver 6.6.30 by T.Yoshimura----END
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'M_企業仕入先.仕入先略称,'
			SET @agstrQuery_BK_T = @agstrQuery_BK_T + 'M_企業仕入先.消費税計算区分 '
			
			execute(@agstrQuery + @agstrQuery_BK_T )
			
			IF @@error <> 0
				BEGIN
				SET @intError=500
				GOTO ERROR_ROLLBACK
				END
		END

	
/*-----------------------------------*/
/* ★★WS_仕入先仕入高順位存在チェック★★ */
/*-----------------------------------*/


SET @numChkCd=0

SELECT
	@numChkCd=count(WS_仕入先仕入高順位.企業CD)
FROM 
	WS_仕入先仕入高順位 
WHERE 
	WS_仕入先仕入高順位.企業CD=@KigyoCd
AND 	WS_仕入先仕入高順位.SESSIONID=@SessionID
AND	WS_仕入先仕入高順位.作成日時=@SystemDate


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