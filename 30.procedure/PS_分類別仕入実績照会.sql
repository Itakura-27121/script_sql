SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



DROP  PROCEDURE PS_分類別仕入実績照会

GO



CREATE                     PROCEDURE PS_分類別仕入実績照会
	 @SessionID varchar(20)			/* ｾｯｼｮﾝＩＤ */
	,@SysDate varchar(19)				/* 作成日時 */
	,@intKigyouCd int						/* 企業CD */
	,@varDateF varchar(10)			/* 仕入日FROM */
	,@varDateT varchar(10)			/* 仕入日TO */
	,@intShuturyoku int					/* 出力単位（0：地区別 1：業態別） */
	,@intTenpoKbn int						/* 店舗区分（1：本部    1以外：店舗） */
	,@varTenpoCd varchar(5000)	/* 選択店舗 */

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PS_分類別仕入実績照会
//  版数			: 3.10.6
//  機能概要	: 
//  引数			: 	@intKigyouCd		企業CD
									@intTenpoCd		店舗CD
									@varDateF 		仕入日FROM
									@varDateT		仕入日TO
									@intShuturyoku 	出力単位
									@intTenpoKbn 	店舗区分
									@varTenpoCd 	選択店舗
									@intTenpoCnt 	選択店舗件数
//  戻り値		:
//  備考			:
//  更新履歴　: 2001/04/17 	Ver 001 	by 大谷
//  更新履歴　: 2001/04/19 	Ver 002 	by 大谷
//  更新履歴　: 2002/03/20 	Ver 1.1.1 レスポンス改善	By J.Yamaguchi
//  更新履歴　: 2003/10/06 	Ver 3.10.6 部門対応	By 山村
//  更新履歴　: 2004/01/09 	Ver 4.1.9 マスタにない部門で実績があるデータも表示するように修正	By 山村
//  更新履歴　: 2004/11/05 	Ver 4.11.5 店舗区分：店舗のみの条件句を削除(本部・配送部門の仕入実績も対象とする)	By toho大森
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @intError int				/* エラーコード */
DECLARE @agstrQuery		varchar(8000)	--SQL文字列
DECLARE @numChkCd INT
/*------------------*/
/*       処理      	     */
/*------------------*/
BEGIN TRANSACTION

	SET @varTenpoCd = replace(@varTenpoCd,'.',',')

	SET @agstrQuery = 'INSERT INTO WS_分類別仕入実績一覧 '
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + @SessionID + ','
	SET @agstrQuery = @agstrQuery + '''' + @SysDate + ''','

	if @intShuturyoku = 0
		begin
			SET @agstrQuery = @agstrQuery + '  M_店舗.地区CD,'
			SET @agstrQuery = @agstrQuery + '  M_地区.地区名称,'
		end
	else
		begin
			SET @agstrQuery = @agstrQuery + '  M_店舗.業態CD,'
			SET @agstrQuery = @agstrQuery + '  M_業態.業態名称,'
		end

	SET @agstrQuery = @agstrQuery + '  M_店舗.店舗CD,'
	SET @agstrQuery = @agstrQuery + '  M_店舗.店舗名称,'
	SET @agstrQuery = @agstrQuery + '  CASE WHEN M_部門.部門CD IS NULL THEN 0 ELSE M_部門.部門CD END,'
	SET @agstrQuery = @agstrQuery + '  M_部門.部門名称,'
	SET @agstrQuery = @agstrQuery + '  M_大分類.科目CD,'
	SET @agstrQuery = @agstrQuery + '  M_科目.科目名称,'
	SET @agstrQuery = @agstrQuery + '  M_大分類.大分類CD,'
	SET @agstrQuery = @agstrQuery + '  M_大分類.大分類名称,'
	SET @agstrQuery = @agstrQuery + '  CASE WHEN WS_仕入日次実績F.仕入実績金額 IS NULL THEN 0 ELSE WS_仕入日次実績F.仕入実績金額 END '

	SET @agstrQuery = @agstrQuery + ' FROM '
	SET @agstrQuery = @agstrQuery + '  M_店舗 '

	SET @agstrQuery = @agstrQuery + '  LEFT JOIN (SELECT 企業CD,店舗CD,部門CD,部門名称 FROM M_部門 '
	SET @agstrQuery = @agstrQuery + '             UNION SELECT  S_仕入日次実績F.企業CD, S_仕入日次実績F.店舗CD, S_仕入日次実績F.部門CD,部門名称 '
	SET @agstrQuery = @agstrQuery + '             FROM  S_仕入日次実績F LEFT JOIN M_部門 ON S_仕入日次実績F.企業CD=M_部門.企業CD AND S_仕入日次実績F.店舗CD=M_部門.店舗CD  AND S_仕入日次実績F.部門CD=M_部門.部門CD  '
	SET @agstrQuery = @agstrQuery + '	          WHERE S_仕入日次実績F.企業CD = ' + CONVERT(VARCHAR,@intKigyouCd) + ' AND S_仕入日次実績F.仕入日 Between ''' + @varDateF + ''' And ''' + @varDateT + ''''
	SET @agstrQuery = @agstrQuery + ' 	          GROUP BY S_仕入日次実績F.企業CD, S_仕入日次実績F.店舗CD, S_仕入日次実績F.部門CD,部門名称) AS M_部門 ON '
	SET @agstrQuery = @agstrQuery + '        M_店舗.企業CD = M_部門.企業CD '
	SET @agstrQuery = @agstrQuery + '    AND M_店舗.店舗CD = M_部門.店舗CD '

	if @intShuturyoku = 0
		begin
			SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_地区 ON '
			SET @agstrQuery = @agstrQuery + '        M_店舗.企業CD = M_地区.企業CD '
			SET @agstrQuery = @agstrQuery + '    AND M_店舗.地区CD = M_地区.地区CD '
		end
	else
		begin
			SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_業態 ON '
			SET @agstrQuery = @agstrQuery + '        M_店舗.企業CD = M_業態.企業CD '
			SET @agstrQuery = @agstrQuery + '    AND M_店舗.業態CD = M_業態.業態CD '
		end


	SET @agstrQuery = @agstrQuery + '  LEFT  JOIN M_大分類 ON '
	SET @agstrQuery = @agstrQuery + '        M_店舗.企業CD = M_大分類.企業CD '
	SET @agstrQuery = @agstrQuery + '  LEFT  JOIN M_科目 ON '
	SET @agstrQuery = @agstrQuery + '        M_大分類.企業CD = M_科目.企業CD '
	SET @agstrQuery = @agstrQuery + '   AND  M_大分類.科目CD = M_科目.科目CD '
	SET @agstrQuery = @agstrQuery + '  LEFT  JOIN '

	SET @agstrQuery = @agstrQuery + '        ('
	SET @agstrQuery = @agstrQuery + '         SELECT '
	SET @agstrQuery = @agstrQuery + '           S_仕入日次実績F.企業CD,'
	SET @agstrQuery = @agstrQuery + '           S_仕入日次実績F.店舗CD,'
	SET @agstrQuery = @agstrQuery + '           S_仕入日次実績F.部門CD,'
	SET @agstrQuery = @agstrQuery + '           M_企業食材.大分類CD,'

-- 本部の時本部単価使用
	IF @intTenpoKbn = 3 
		SET @agstrQuery = @agstrQuery + '           SUM(S_仕入日次実績F.仕入実績金額) AS 仕入実績金額 '
	ELSE
		SET @agstrQuery = @agstrQuery + '           SUM(S_仕入日次実績F.店舗仕入実績金額) AS 仕入実績金額 '

	SET @agstrQuery = @agstrQuery + '         FROM' 
	SET @agstrQuery = @agstrQuery + '           S_仕入日次実績F'
	SET @agstrQuery = @agstrQuery + '           LEFT  JOIN M_企業食材 ON'
	SET @agstrQuery = @agstrQuery + '                 S_仕入日次実績F.企業CD = M_企業食材.企業CD'
	SET @agstrQuery = @agstrQuery + '             AND S_仕入日次実績F.企業食材CD = M_企業食材.企業食材CD'
	SET @agstrQuery = @agstrQuery + '         WHERE'
	SET @agstrQuery = @agstrQuery + '                 S_仕入日次実績F.企業CD = ' + CONVERT(VARCHAR,@intKigyouCd)
	SET @agstrQuery = @agstrQuery + '             AND (S_仕入日次実績F.仕入日 Between ''' + @varDateF + ''' And ''' + @varDateT + ''' OR S_仕入日次実績F.仕入日 IS NULL) '
	SET @agstrQuery = @agstrQuery + '         GROUP BY'
	SET @agstrQuery = @agstrQuery + '             S_仕入日次実績F.企業CD,'
	SET @agstrQuery = @agstrQuery + '             S_仕入日次実績F.店舗CD,'
	SET @agstrQuery = @agstrQuery + '             S_仕入日次実績F.部門CD,'
	SET @agstrQuery = @agstrQuery + '             M_企業食材.大分類CD'
	SET @agstrQuery = @agstrQuery + '           ) AS WS_仕入日次実績F ON' 

	SET @agstrQuery = @agstrQuery + '             M_店舗.企業CD = WS_仕入日次実績F.企業CD'
	SET @agstrQuery = @agstrQuery + '         AND M_店舗.店舗CD = WS_仕入日次実績F.店舗CD'
	SET @agstrQuery = @agstrQuery + '         AND isnull(M_部門.部門CD,0) = WS_仕入日次実績F.部門CD'
	SET @agstrQuery = @agstrQuery + '         AND M_大分類.大分類CD = WS_仕入日次実績F.大分類CD'


	SET @agstrQuery = @agstrQuery + ' WHERE'
--	SET @agstrQuery = @agstrQuery + '      M_店舗.店舗区分 = 0'
--	SET @agstrQuery = @agstrQuery + '  AND M_店舗.企業CD = ' + CONVERT(VARCHAR,@intKigyouCd)
	SET @agstrQuery = @agstrQuery + '      M_店舗.企業CD = ' + CONVERT(VARCHAR,@intKigyouCd)

--店舗選択なし以外の時は店舗を絞り込む
	IF @varTenpoCd <> '0'
		SET @agstrQuery = @agstrQuery + '  AND M_店舗.店舗CD IN (' + @varTenpoCd + ') '


--SQLの実行
	EXECUTE (@agstrQuery)

	SET @intError = @@error

		/* エラー時処理*/
	IF @intError <> 0  GOTO Error_RollBack

/*-------------------------------------------*/
/* ★★WS_分類別仕入実績一覧存在チェック★★ */
/*-------------------------------------------*/

SET @numChkCd=0

SELECT
	@numChkCd=count(*)
FROM 
	WS_分類別仕入実績一覧 
WHERE 
			SESSIONID=@SessionID
	AND	作成日時=@SysDate

IF @numChkCd=0
	BEGIN
		SET @intError=-1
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

