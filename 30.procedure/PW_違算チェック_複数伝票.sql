if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_違算チェック_複数伝票]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_違算チェック_複数伝票]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PW_違算チェック_複数伝票
     @varAspitId           nvarchar(60)
    ,@varCreateDateTime    nvarchar(26)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PW_違算チェック_複数伝票]
 *  機能概要    : 伝票単位の消費税計算を実施（伝票データの作成）
 *  引数        : @varAspitId         : AspitID
 *              : @varCreateDateTime  : 作成日時
 *  戻り値      : 正常終了：0  デッドロック：2003  タイムアウト：2002  その他異常終了：2001
 *  備考        : 事前に以下テーブルに計算対象データの登録をしておく事
 *              :   ・W_違算チェック_対象伝票
 *              : チェック結果は以下テーブルに登録される
 *              :   ・S_違算伝票明細
 *  更新履歴    : Rev 19.3.26 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
 ************************************************************************/
    DECLARE @strSQL             NVARCHAR(MAX)   -- SQL文
    DECLARE @strParam           NVARCHAR(MAX)   -- パラメータ
    DECLARE @errorCode          INT             -- エラーコード

    /*
    事前ワーク登録された伝票の違算をチェックし、違算が存在する場合はS_違算伝票明細に対象行のデータを登録する。
    逆に違算が無ければ削除する
    DELETE - INSERT
    */
    SET @strSQL = ''
    SET @strSQL = @strSQL + 'DELETE '
    SET @strSQL = @strSQL + '  FROM S_違算伝票明細'
	SET @strSQL = @strSQL + ' WHERE EXISTS'
	SET @strSQL = @strSQL + '       (SELECT ''X'' '
	SET @strSQL = @strSQL + '          FROM W_違算チェック_対象伝票 WITH(NOLOCK)'
	SET @strSQL = @strSQL + '         WHERE W_違算チェック_対象伝票.[作成日時]      = @createDateTime '
    SET @strSQL = @strSQL + '           AND W_違算チェック_対象伝票.[AspitID]       = @aspitId '
	SET @strSQL = @strSQL + '           AND W_違算チェック_対象伝票.[企業CD]        = S_違算伝票明細.[企業CD]'
    SET @strSQL = @strSQL + '           AND W_違算チェック_対象伝票.[企業伝票番号]  = S_違算伝票明細.[企業伝票番号]'
	SET @strSQL = @strSQL + '       )'
	-- SQL実行
	SET @strParam=N'@createDateTime NVARCHAR(26), @aspitID NVARCHAR(60)'
	EXECUTE sp_executesql @strSQL, @strParam, @createDateTime=@varCreateDateTime, @aspitID=@varAspitId
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*
	伝票単位の差異をチェック
	*/
	SET @strSQL = ''
    SET @strSQL = @strSQL + 'INSERT INTO S_違算伝票明細'
	SET @strSQL = @strSQL + '     ( 企業CD'
	SET @strSQL = @strSQL + '     , 企業伝票番号'
	SET @strSQL = @strSQL + '     , 行番号'
	SET @strSQL = @strSQL + '     ) '
	SET @strSQL = @strSQL + 'SELECT W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '     , W_違算チェック_対象伝票.[企業伝票番号]'
	SET @strSQL = @strSQL + '     , 0 AS 行番号'
	SET @strSQL = @strSQL + '  FROM W_違算チェック_対象伝票 WITH(NOLOCK)'
	--仕入伝票JOIN
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       S_仕入伝票HF'
	SET @strSQL = @strSQL + '    ON S_仕入伝票HF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_仕入伝票HF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       S_仕入伝票ｻﾌﾞHF'
	SET @strSQL = @strSQL + '    ON S_仕入伝票ｻﾌﾞHF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_仕入伝票ｻﾌﾞHF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	--売上伝票JOIN
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       S_売上伝票HF'
	SET @strSQL = @strSQL + '    ON S_売上伝票HF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_売上伝票HF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       S_売上伝票ｻﾌﾞHF'
	SET @strSQL = @strSQL + '    ON S_売上伝票ｻﾌﾞHF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_売上伝票ｻﾌﾞHF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	--仕入先、仕入先営業所マスタJOIN
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       M_仕入先 WITH(NOLOCK)'
	SET @strSQL = @strSQL + '    ON M_仕入先.[仕入先CD] = IsNull(S_仕入伝票HF.仕入先CD, S_売上伝票HF.仕入先CD)'
	SET @strSQL = @strSQL + '  LEFT JOIN'
	SET @strSQL = @strSQL + '       M_仕入先営業所 WITH(NOLOCK)'
	SET @strSQL = @strSQL + '    ON M_仕入先営業所.[仕入先CD] = IsNull(S_仕入伝票HF.仕入先CD, S_売上伝票HF.仕入先CD)'
	SET @strSQL = @strSQL + '   AND M_仕入先営業所.[営業所CD] = IsNull(S_仕入伝票HF.仕入先営業所CD, S_売上伝票HF.仕入先営業所CD)'
	--違算抽出条件
	SET @strSQL = @strSQL + ' WHERE W_違算チェック_対象伝票.[作成日時]　= @createDateTime '
    SET @strSQL = @strSQL + '   AND W_違算チェック_対象伝票.[AspitID]　= @aspitId '
	--違算チェック（税抜金額、消費税、税率ﾌﾗｸﾞ）　※片方の伝票のみ存在し、金額"0"の場合は違算とならないようにする
	SET @strSQL = @strSQL + '   AND (   (IsNull(S_仕入伝票HF.店舗伝票合計金額      , 0) - IsNull(S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額, 0)) <> (IsNull(S_売上伝票HF.店舗伝票合計金額      , 0) - IsNull(S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額, 0))'
	SET @strSQL = @strSQL + '        OR (IsNull(S_仕入伝票HF.伝票合計金額          , 0) - IsNull(S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額    , 0)) <> (IsNull(S_売上伝票HF.伝票合計金額          , 0) - IsNull(S_売上伝票ｻﾌﾞHF.伝票内税消費税金額    , 0))'
	SET @strSQL = @strSQL + '        OR (IsNull(S_仕入伝票HF.店舗伝票外税消費税金額, 0) + IsNull(S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額, 0)) <> (IsNull(S_売上伝票HF.店舗伝票外税消費税金額, 0) + IsNull(S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額, 0))'
	SET @strSQL = @strSQL + '        OR (IsNull(S_仕入伝票HF.伝票外税消費税金額    , 0) + IsNull(S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額    , 0)) <> (IsNull(S_売上伝票HF.伝票外税消費税金額    , 0) + IsNull(S_売上伝票ｻﾌﾞHF.伝票内税消費税金額    , 0))'
	SET @strSQL = @strSQL + '        OR IsNull(S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額    , 0) <> IsNull(S_売上伝票ｻﾌﾞHF.伝票非課税対象金額    , 0)'
	SET @strSQL = @strSQL + '        OR IsNull(S_仕入伝票ｻﾌﾞHF.店舗伝票非課税対象金額, 0) <> IsNull(S_売上伝票ｻﾌﾞHF.店舗伝票非課税対象金額, 0)'
	SET @strSQL = @strSQL + '        OR S_仕入伝票HF.旧税率ﾌﾗｸﾞ <> S_売上伝票HF.旧税率ﾌﾗｸﾞ' --片方NULLだとFALSE
	SET @strSQL = @strSQL + '       )'
	SET @strSQL = @strSQL + '   AND IsNull([M_仕入先営業所].[発注区分], [M_仕入先].[発注区分]) NOT IN (3, 4)'
	-- SQL実行
	SET @strParam=N'@createDateTime NVARCHAR(26), @aspitID NVARCHAR(60)'
	EXECUTE sp_executesql @strSQL, @strParam, @createDateTime=@varCreateDateTime, @aspitID=@varAspitId
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back

	/*
	明細単位の差異をチェック
	（仕入伝票、売上伝票の両方の伝票が存在する場合のみ明細単位チェックを実施）
	*/
	SET @strSQL = ''
    SET @strSQL = @strSQL + 'INSERT INTO S_違算伝票明細'
	SET @strSQL = @strSQL + '     ( 企業CD'
	SET @strSQL = @strSQL + '     , 企業伝票番号'
	SET @strSQL = @strSQL + '     , 行番号'
	SET @strSQL = @strSQL + '     ) '
	SET @strSQL = @strSQL + 'SELECT W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '     , W_違算チェック_対象伝票.[企業伝票番号]'
	SET @strSQL = @strSQL + '     , IsNull(S_仕入伝票MF.[行番号], S_売上伝票MF.[行番号])'
	SET @strSQL = @strSQL + '  FROM W_違算チェック_対象伝票 WITH(NOLOCK)'
	--仕入伝票JOIN
	SET @strSQL = @strSQL + ' INNER JOIN'
	SET @strSQL = @strSQL + '       S_仕入伝票MF'
	SET @strSQL = @strSQL + '    ON S_仕入伝票MF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_仕入伝票MF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	--売上伝票JOIN
	SET @strSQL = @strSQL + ' INNER JOIN'
	SET @strSQL = @strSQL + '       S_売上伝票MF'
	SET @strSQL = @strSQL + '    ON S_売上伝票MF.[企業CD]       = W_違算チェック_対象伝票.[企業CD]'
	SET @strSQL = @strSQL + '   AND S_売上伝票MF.[企業伝票番号] = W_違算チェック_対象伝票.[企業伝票番号]'
	SET @strSQL = @strSQL + '   AND S_売上伝票MF.[行番号]       = IsNull(S_仕入伝票MF.[行番号], S_売上伝票MF.[行番号])'
	--違算抽出条件
	SET @strSQL = @strSQL + ' WHERE W_違算チェック_対象伝票.[作成日時]　= @createDateTime '
    SET @strSQL = @strSQL + '   AND W_違算チェック_対象伝票.[AspitID]　= @aspitId '
	--違算チェック（数量、単価、金額、税抜単価、消費税区分、消費税率区分）
	SET @strSQL = @strSQL + '   AND (   S_仕入伝票MF.仕入数量     <> S_売上伝票MF.売上数量'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.仕入単価     <> S_売上伝票MF.売上単価'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.仕入金額     <> S_売上伝票MF.売上金額'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.税抜単価     <> S_売上伝票MF.税抜単価'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.店舗仕入単価 <> S_売上伝票MF.店舗売上単価'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.店舗仕入金額 <> S_売上伝票MF.店舗売上金額'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.店舗税抜単価 <> S_売上伝票MF.店舗税抜単価'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.消費税区分   <> S_売上伝票MF.消費税区分'
	SET @strSQL = @strSQL + '        OR S_仕入伝票MF.消費税率区分 <> S_売上伝票MF.消費税率区分'
	SET @strSQL = @strSQL + '       )'
	-- SQL実行
	SET @strParam=N'@createDateTime NVARCHAR(26), @aspitID NVARCHAR(60)'
	EXECUTE sp_executesql @strSQL, @strParam, @createDateTime=@varCreateDateTime, @aspitID=@varAspitId
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back
    
	--正常終了
    RETURN 0

/* エラー時処理 */
Error_Back:
	IF @errorCode = 1205 RETURN 2003	--デッドロック
	IF @errorCode = -2   RETURN 2002	--タイムアウト
	RETURN 2001							--その他エラー
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

