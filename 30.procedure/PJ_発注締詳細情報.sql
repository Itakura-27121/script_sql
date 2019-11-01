if exists (select * from dbo.sysobjects where id = object_id(N'[PJ_発注締詳細情報]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PJ_発注締詳細情報
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PJ_発注締詳細情報
     @intHyojiNaiyo int                   /* 検索部の指定表示内容（0:仕入先情報のみ、1:仕入先+企業情報）          */
    ,@intShimeJokyo int                   /* 検索部の指定締状況（0:未処理・処理中、1:済、2:全て）                 */
    ,@strHikisuHacchuDate varchar(10)     /* 引数発注日（YYYY/MM/DD）                                             */
    ,@strShimeTaisyoHacchuDate varchar(10)/* 締対象発注日（YYYY/MM/DD）※0時～4時はシステム日付-1日がセットされる */
    ,@strShimeTime varchar(5)             /* 締時間（HH:MM）        */
    ,@lngShiiresakiCode varchar(8) = 0    /* 仕入先コード（省略可） */
    ,@lngEigyoshoCode varchar(4) = -1     /* 営業所コード（省略可） */
    ,@lngKigyoCode varchar(8) = 0         /* 企業コード  （省略可） */

AS
/*====================================================================
 *  関数名　: PJ_発注締詳細情報
 *  機能概要: 引数の発注日締時間の発注締め処理状況を取得し、結果を返す
 *  引数　　: @intHyojiNaiyo int                    :検索部の指定表示内容（0:仕入先情報のみ、1:仕入先+企業情報）
 *  　　　　: @intShimeJokyo int                    :検索部の指定締状況（0:未処理・処理中、1:済、2:全て）
 *  　　　　: @strHikisuHacchuDate varchar(10)      :引数発注日（YYYY/MM/DD）
 *  　　　　: @strShimeTaisyoHacchuDate varchar(10) :締対象発注日（YYYY/MM/DD）※0時～4時はシステム日付-1日がセットされる
 *  　　　　: @strShimeTime  varchar(5)             :締時間（HH:MM）
 *  　　　　: @lngShiiresakiCode varchar(8)         :仕入先コード（省略可） ※画面からは指定無し
 *  　　　　: @lngEigyoshoCode   varchar(4)         :営業所コード（省略可） ※画面からは指定無し
 *  　　　　: @lngKigyoCode      varchar(8)         :企業コード  （省略可） ※画面からは指定無し
 *  戻り値　: 取得データ、エラーコード
 *  備考　　:
 *  更新履歴: Rev 17.12.4  No.17_075  発注締状況表示機能の改修(s-796) by 土井
 *====================================================================*/

/* 定義 */
DECLARE @sqlAll               varchar(MAX)
DECLARE @sqlWhere_ShimeJokyo  varchar(50)
DECLARE @sqlWhere_Shiiresaki  varchar(50)
DECLARE @sqlWhere_Eigyosho    varchar(50)
DECLARE @sqlWhere_Kigyo       varchar(50)

SET @sqlAll = ''

/*====================================*
  検索部の締状況に応じたwhere句を生成
 *====================================*/
SET @sqlWhere_ShimeJokyo = ''
BEGIN
IF @intShimeJokyo = 0
	BEGIN
	SET @sqlWhere_ShimeJokyo  = ' AND 締対象店舗F.処理ﾌﾗｸﾞ < 9'
	END
ELSE IF @intShimeJokyo = 1
	BEGIN
	SET @sqlWhere_ShimeJokyo  = ' AND 締対象店舗F.処理ﾌﾗｸﾞ = 9'
	END
END

/*====================================*
  仕入先コードのwhere句を生成
 *====================================*/
SET @sqlWhere_Shiiresaki = ''
BEGIN
IF @lngShiiresakiCode <> 0
	BEGIN
	SET @sqlWhere_Shiiresaki  = ' AND 締対象店舗F.仕入先CD = ' + @lngShiiresakiCode
	END
END

/*====================================*
  営業所コードのwhere句を生成
 *====================================*/
SET @sqlWhere_Eigyosho = ''
BEGIN
IF @lngEigyoshoCode <> -1
	BEGIN
	SET @sqlWhere_Eigyosho  = ' AND 締対象店舗F.営業所CD = ' + @lngEigyoshoCode
	END
END

/*====================================*
  企業コードのwhere句を生成
 *====================================*/
SET @sqlWhere_Kigyo = ''
BEGIN
IF @lngKigyoCode <> 0
	BEGIN
	SET @sqlWhere_Kigyo  = ' AND 締対象店舗F.企業CD = ' + @lngKigyoCode
	END
END


/*=====================*
  発注締詳細情報の取得
 *=====================*/
BEGIN
IF (@intHyojiNaiyo = 0)
	--仕入先営業所情報のみ取得
	BEGIN

	SET @sqlAll = @sqlAll + 
	'SELECT ''' + @strHikisuHacchuDate + ''' 発注日' +
	'     ,''' +  @strShimeTime + ''' 締時間' +
	'     , MIN(締対象店舗F.処理ﾌﾗｸﾞ) 処理ﾌﾗｸﾞ' +
    '     , CASE MIN(締対象店舗F.処理ﾌﾗｸﾞ)' +
    '            WHEN 0 THEN ''未''' +
    '            WHEN 1 THEN ''締処理中 他''' +
    '            WHEN 2 THEN ''締処理中 他''' +
    '            WHEN 7 THEN ''伝票生成済(ﾌｧｲﾙ未作成)''' +
    '            WHEN 8 THEN ''ﾌｧｲﾙ作成中''' +
    '            WHEN 9 THEN ''済''' +
    '        END 処理ｽﾃｰﾀｽ' +
	'     , 締対象店舗F.仕入先CD' +
	'     , 締対象店舗F.仕入先名' +
	'     , 締対象店舗F.営業所CD' +
	'     , 締対象店舗F.営業所名' +
	'     , 締対象店舗F.発注区分' +
	'     , CASE 締対象店舗F.発注区分' +
	'            WHEN 0 THEN ''WEB(DAT)''' +
	'            WHEN 1 THEN ''FTP''' +
	'            WHEN 2 THEN ''WEB''' +
	'            WHEN 3 THEN ''FAX''' +
	'            WHEN 4 THEN ''未参加''' +
	'        END 発注区分名' +
	'     , CASE WHEN MIN(締対象店舗F.処理ﾌﾗｸﾞ)=9 THEN' +
	'                 MAX(締対象店舗F.処理終了時間)' +
	'            ELSE ''''' +
	'       END 処理終了時間' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,'''')) 営業所緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')) 営業所緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,'''')) 営業所緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,'''')) 営業所緊急FAX番号' +
    '     , IsNull(M_緊急連絡先_取引先.担当者,'''') 仕入先緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''') 仕入先緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先.電話番号,'''') 仕入先緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先.FAX1,'''') 仕入先緊急FAX番号' +
	'  FROM H_締対象店舗F 締対象店舗F WITH(NOLOCK)' +
	'  LEFT JOIN M_緊急連絡先_取引先 M_緊急連絡先_取引先_営業所  WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.企業CD,0))' +
	'   AND 締対象店舗F.営業所CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.枝,0))' +
	'  LEFT JOIN M_緊急連絡先_取引先 WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.企業CD,0))' +
	'   AND CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.枝,0)) = 0' +
	' WHERE 締対象店舗F.発注日 = ''' + @strShimeTaisyoHacchuDate + '''' +
	'   AND 締対象店舗F.締時間 = ''' + @strShimeTime + ''''
         + @sqlWhere_ShimeJokyo
         + @sqlWhere_Shiiresaki
         + @sqlWhere_Eigyosho
         + @sqlWhere_Kigyo +
	' GROUP BY 締対象店舗F.仕入先CD' +
	'        , 締対象店舗F.仕入先名' +
	'        , 締対象店舗F.営業所CD' +
	'        , 締対象店舗F.営業所名' +
	'        , 締対象店舗F.発注区分' +
	'        , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,''''))' +
    '        , IsNull(M_緊急連絡先_取引先.担当者,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.電話番号,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.FAX1,'''')' +
	' UNION  ' +
	'SELECT ''' + @strHikisuHacchuDate + ''' 発注日' +
	'     , ''' + @strShimeTime + ''' 締時間' +
	'     , MIN(締対象店舗F.処理ﾌﾗｸﾞ) 処理ﾌﾗｸﾞ' +
    '     , CASE MIN(締対象店舗F.処理ﾌﾗｸﾞ)' +
    '            WHEN 0 THEN ''未''' +
    '            WHEN 1 THEN ''締処理中 他''' +
    '            WHEN 2 THEN ''締処理中 他''' +
    '            WHEN 7 THEN ''伝票生成済(ﾌｧｲﾙ未作成)''' +
    '            WHEN 8 THEN ''ﾌｧｲﾙ作成中''' +
    '            WHEN 9 THEN ''済''' +
    '        END 処理ｽﾃｰﾀｽ' +
	'     , 締対象店舗F.仕入先CD' +
	'     , 締対象店舗F.仕入先名' +
	'     , 締対象店舗F.営業所CD' +
	'     , 締対象店舗F.営業所名' +
	'     , 締対象店舗F.発注区分' +
	'     , CASE 締対象店舗F.発注区分' +
	'            WHEN 0 THEN ''WEB(DAT)''' +
	'            WHEN 1 THEN ''FTP''' +
	'            WHEN 2 THEN ''WEB''' +
	'            WHEN 3 THEN ''FAX''' +
	'            WHEN 4 THEN ''未参加''' +
	'        END 発注区分名' +
	'     , CASE WHEN MIN(締対象店舗F.処理ﾌﾗｸﾞ)=9 THEN' +
	'                 MAX(締対象店舗F.処理終了時間)' +
	'            ELSE ''''' +
	'       END 処理終了時間' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,'''')) 営業所緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')) 営業所緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,'''')) 営業所緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,'''')) 営業所緊急FAX番号' +
    '     , IsNull(M_緊急連絡先_取引先.担当者,'''') 仕入先緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''') 仕入先緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先.電話番号,'''') 仕入先緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先.FAX1,'''') 仕入先緊急FAX番号' +
	'  FROM TMP_H_締対象店舗F 締対象店舗F WITH(NOLOCK)' +
	'  LEFT JOIN M_緊急連絡先_取引先 M_緊急連絡先_取引先_営業所  WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = M_緊急連絡先_取引先_営業所.企業CD' +
	'   AND 締対象店舗F.営業所CD = M_緊急連絡先_取引先_営業所.枝' +
	'  LEFT JOIN M_緊急連絡先_取引先 WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.企業CD,0))' +
	'   AND CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.枝,0)) = 0' +
	' WHERE 締対象店舗F.発注日 = ''' + @strShimeTaisyoHacchuDate + '''' +
	'   AND 締対象店舗F.締時間 = ''' + @strShimeTime + ''''
         + @sqlWhere_ShimeJokyo
         + @sqlWhere_Shiiresaki
         + @sqlWhere_Eigyosho
         + @sqlWhere_Kigyo +
	' GROUP BY 締対象店舗F.仕入先CD' +
	'        , 締対象店舗F.仕入先名' +
	'        , 締対象店舗F.営業所CD' +
	'        , 締対象店舗F.営業所名' +
	'        , 締対象店舗F.発注区分' +
	'        , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,''''))' +
    '        , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,''''))' +
    '        , IsNull(M_緊急連絡先_取引先.担当者,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.電話番号,'''')' +
    '        , IsNull(M_緊急連絡先_取引先.FAX1,'''')' +
    ' ORDER BY 処理ﾌﾗｸﾞ' +
    '        , 仕入先CD' +
    '        , 営業所CD'

	END

ELSE
	--仕入先営業所＋企業情報を取得
	BEGIN

	SET @sqlAll = @sqlAll + 
	'SELECT DISTINCT' +
	'       ''' + @strHikisuHacchuDate + ''' 発注日' +
	'     , ''' + @strShimeTime + ''' 締時間' +
	'     , 締対象店舗F.処理ﾌﾗｸﾞ' +
    '     , CASE 締対象店舗F.処理ﾌﾗｸﾞ' +
    '            WHEN 0 THEN ''未''' +
    '            WHEN 1 THEN ''締処理中''' +
    '            WHEN 2 THEN ''締処理中''' +
    '            WHEN 7 THEN ''伝票生成済(ﾌｧｲﾙ未作成)''' +
    '            WHEN 8 THEN ''ﾌｧｲﾙ作成中''' +
    '            WHEN 9 THEN ''済''' +
    '        END 処理ｽﾃｰﾀｽ' +
	'     , 締対象店舗F.仕入先CD' +
	'     , 締対象店舗F.仕入先名' +
	'     , 締対象店舗F.営業所CD' +
	'     , 締対象店舗F.営業所名' +
	'     , 締対象店舗F.発注区分' +
	'     , CASE 締対象店舗F.発注区分' +
	'            WHEN 0 THEN ''WEB(DAT)''' +
	'            WHEN 1 THEN ''FTP''' +
	'            WHEN 2 THEN ''WEB''' +
	'            WHEN 3 THEN ''FAX''' +
	'            WHEN 4 THEN ''未参加''' +
	'        END 発注区分名' +
	'     , 締対象店舗F.企業CD' +
	'     , 締対象店舗F.企業名' +
	'     , CASE WHEN 締対象店舗F.処理ﾌﾗｸﾞ=9 THEN' +
	'                 締対象店舗F.処理終了時間' +
	'            ELSE ''''' +
	'       END 処理終了時間' +
    '     , M_営業担当者.担当者氏名 ASPIT営業担当' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,'''')) 営業所緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')) 営業所緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,'''')) 営業所緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,'''')) 営業所緊急FAX番号' +
    '     , IsNull(M_緊急連絡先_取引先.担当者,'''') 仕入先緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''') 仕入先緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先.電話番号,'''') 仕入先緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先.FAX1,'''') 仕入先緊急FAX番号' +
	'  FROM H_締対象店舗F 締対象店舗F WITH(NOLOCK)' +
    '  LEFT JOIN M_企業営業担当者 WITH(NOLOCK)' +
    '    ON 締対象店舗F.企業CD = M_企業営業担当者.企業CD' +
    '  LEFT JOIN M_営業担当者 WITH(NOLOCK)' +
    '    ON M_企業営業担当者.担当者CD = M_営業担当者.担当者CD' +
	'  LEFT JOIN M_緊急連絡先_取引先 M_緊急連絡先_取引先_営業所  WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.企業CD,0))' +
	'   AND 締対象店舗F.営業所CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.枝,0))' +
	'  LEFT JOIN M_緊急連絡先_取引先 WITH(NOLOCK)' +
	'    ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.企業CD,0))' +
	'   AND CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.枝,0)) = 0' +
	' WHERE 締対象店舗F.発注日 = ''' + @strShimeTaisyoHacchuDate + '''' +
	'   AND 締対象店舗F.締時間 = ''' + @strShimeTime + ''''	 
         + @sqlWhere_ShimeJokyo
		 + @sqlWhere_Shiiresaki
         + @sqlWhere_Eigyosho
         + @sqlWhere_Kigyo +
	' UNION ' +
	'SELECT DISTINCT' +
    '       ''' + @strHikisuHacchuDate + ''' 発注日' +
    '     , ''' + @strShimeTime + ''' 締時間' +
    '     , 締対象店舗F.処理ﾌﾗｸﾞ' +
    '     , CASE 締対象店舗F.処理ﾌﾗｸﾞ' +
    '        WHEN 0 THEN ''未''' +
    '        WHEN 1 THEN ''締処理中''' +
    '        WHEN 2 THEN ''締処理中''' +
    '        WHEN 7 THEN ''伝票生成済(ﾌｧｲﾙ未作成)''' +
    '        WHEN 8 THEN ''ﾌｧｲﾙ作成中''' +
    '        WHEN 9 THEN ''済''' +
    '       END ' +
    '     , 締対象店舗F.仕入先CD' +
    '     , 締対象店舗F.仕入先名' +
    '     , 締対象店舗F.営業所CD' +
    '     , 締対象店舗F.営業所名' +
    '     , 締対象店舗F.発注区分' +
    '     , CASE 締対象店舗F.発注区分' +
    '            WHEN 0 THEN ''WEB(DAT)''' +
    '            WHEN 1 THEN ''FTP''' +
    '            WHEN 2 THEN ''WEB''' +
    '            WHEN 3 THEN ''FAX''' +
    '            WHEN 4 THEN ''未参加''' +
    '        END 発注区分名' +
    '     , 締対象店舗F.企業CD' +
    '     , 締対象店舗F.企業名' +
	'     , CASE WHEN 締対象店舗F.処理ﾌﾗｸﾞ=9 THEN' +
	'                 締対象店舗F.処理終了時間' +
	'            ELSE ''''' +
	'       END 処理終了時間' +
    '     , M_営業担当者.担当者氏名 ASPIT営業担当' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.担当者,IsNull(M_緊急連絡先_取引先.担当者,'''')) 営業所緊急窓口' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.Eﾒｰﾙｱﾄﾞﾚｽ1,IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''')) 営業所緊急ﾒｰﾙｱﾄﾞﾚｽ' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.電話番号,IsNull(M_緊急連絡先_取引先.電話番号,'''')) 営業所緊急電話番号' +
    '     , IsNull(M_緊急連絡先_取引先_営業所.FAX1,IsNull(M_緊急連絡先_取引先.FAX1,'''')) 営業所緊急FAX番号' +
	'	 , IsNull(M_緊急連絡先_取引先.担当者,'''') 仕入先緊急窓口' +
	'	 , IsNull(M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1,'''') 仕入先緊急ﾒｰﾙｱﾄﾞﾚｽ' +
	'	 , IsNull(M_緊急連絡先_取引先.電話番号,'''') 仕入先緊急電話番号' +
	'	 , IsNull(M_緊急連絡先_取引先.FAX1,'''') 仕入先緊急FAX番号' +
	'  FROM TMP_H_締対象店舗F 締対象店舗F WITH(NOLOCK)' +
	'  LEFT JOIN M_企業営業担当者 WITH(NOLOCK)' +
	'	ON 締対象店舗F.企業CD = M_企業営業担当者.企業CD' +
	'  LEFT JOIN M_営業担当者 WITH(NOLOCK)' +
	'	ON M_企業営業担当者.担当者CD = M_営業担当者.担当者CD' +
	'  LEFT JOIN M_緊急連絡先_取引先 M_緊急連絡先_取引先_営業所  WITH(NOLOCK)' +
	'	ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.企業CD,0))' +
	'   AND 締対象店舗F.営業所CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先_営業所.枝,0))' +
	'  LEFT JOIN M_緊急連絡先_取引先 WITH(NOLOCK)' +
	'	ON 締対象店舗F.仕入先CD = CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.企業CD,0))' +
	'   AND CONVERT(NUMERIC,IsNull(M_緊急連絡先_取引先.枝,0)) = 0' +
	' WHERE 締対象店舗F.発注日 = ''' + @strShimeTaisyoHacchuDate + '''' +
	'   AND 締対象店舗F.締時間 = ''' + @strShimeTime + '''' 
         + @sqlWhere_ShimeJokyo
         + @sqlWhere_Shiiresaki
         + @sqlWhere_Eigyosho
         + @sqlWhere_Kigyo +
	' ORDER BY 処理ﾌﾗｸﾞ' +
	'        , 仕入先CD' +
	'		 , 営業所CD' +
	'		 , 企業CD'

	END

END

EXEC(@sqlAll)

RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
