SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO




CREATE    PROCEDURE PW_ｻﾝﾒﾆｭｰ移行
			@DateDiff int
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名			:	PW_ｻﾝﾒﾆｭｰ移行
■	版数			:	1.0.0
■	機能概要		:	ﾒﾆｭｰ移行を行う
■	引数			:@DateDiff 予約日から何日後に移行するか？
■	戻り値			:@retmsg(IN)	エラーメッセージ
■	備考			:
■	更新履歴		: 2002/09/20 	新規作成 by 宮城
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
DECLARE @KigyoCD			numeric(8,0)
DECLARE @TenpoCD			numeric(4,0)
DECLARE @TempDay			varchar(19)
DECLARE @MoveDay			varchar(19)
DECLARE @Yoyakubi			varchar(19)

SET @TempDay = DATEADD(D,-@DateDiff,SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10))
SET @MoveDay = RIGHT('0000' + CONVERT(VARCHAR,Year(GETDATE())),4) + '/' + RIGHT('00' + CONVERT(VARCHAR,Month(GETDATE())),2) + '/' + RIGHT('00' + CONVERT(VARCHAR,Day(GETDATE())),2)
SET @Yoyakubi = RIGHT('0000' + CONVERT(VARCHAR,Year(@TempDay)),4) + '/' + RIGHT('00' + CONVERT(VARCHAR,Month(@TempDay)),2) + '/' + RIGHT('00' + CONVERT(VARCHAR,Day(@TempDay)),2)

--◆M_ｻﾝﾒﾆｭｰ管理Fカーソル定義◆
DECLARE csrTenpo CURSOR  FOR

	SELECT 
		企業CD,
		店舗CD
	FROM 
		M_ｻﾝﾒﾆｭｰ管理
	WHERE
		予約日 <= @Yoyakubi

--◆カーソルのオープン◆
OPEN csrTenpo

BEGIN TRANSACTION	/* トランザクション */

--◆レコードデータの読み込み（M_ｻﾝﾒﾆｭｰ管理F）◆
FETCH NEXT FROM csrTenpo
INTO @KigyoCD,@TenpoCD


--◆取得レコード数分繰り返す（店舗CD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN
	--dbo.M_ｻﾝ店舗ﾒﾆｭｰ
	INSERT INTO WM_ｻﾝ店舗ﾒﾆｭｰ  (移行年月日,企業CD,業態CD,店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,売価,原価,原価率,内容量,ﾁｹｯﾄ区分,ﾁｹｯﾄﾒﾆｭｰCD,ｶｳﾝﾀ,ﾕｰｻﾞID,更新日付)
	SELECT @Yoyakubi,企業CD,業態CD,店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,売価,原価,原価率,内容量,ﾁｹｯﾄ区分,ﾁｹｯﾄﾒﾆｭｰCD,ｶｳﾝﾀ,ﾕｰｻﾞID,更新日付	
	FROM	M_ｻﾝ店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GOTO Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GOTO Error_RollBack

	INSERT INTO M_ｻﾝ店舗ﾒﾆｭｰ  (企業CD,業態CD,店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,売価,原価,原価率,内容量,ﾁｹｯﾄ区分,ﾁｹｯﾄﾒﾆｭｰCD,ｶｳﾝﾀ,ﾕｰｻﾞID,更新日付)
	SELECT 企業CD,業態CD,店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,売価,原価,原価率,内容量,ﾁｹｯﾄ区分,ﾁｹｯﾄﾒﾆｭｰCD,ｶｳﾝﾀ,ﾕｰｻﾞID,更新日付	
	FROM	M_ｻﾝ店舗ﾒﾆｭｰ予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰ予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	--dbo.M_ｻﾝ店舗ﾒﾆｭｰ部門
	INSERT INTO WM_ｻﾝ店舗ﾒﾆｭｰ部門  (移行年月日,企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ部門名称,DM売上対象区分,ﾕｰｻﾞID,更新日付)
	SELECT @Yoyakubi,企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ部門名称,DM売上対象区分,ﾕｰｻﾞID,更新日付
	FROM	M_ｻﾝ店舗ﾒﾆｭｰ部門
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰ部門
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	INSERT INTO M_ｻﾝ店舗ﾒﾆｭｰ部門  (企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ部門名称,DM売上対象区分,ﾕｰｻﾞID,更新日付)
	SELECT 企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ部門名称,DM売上対象区分,ﾕｰｻﾞID,更新日付
	FROM	M_ｻﾝ店舗ﾒﾆｭｰ部門予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰ部門予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	--dbo.M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ
	INSERT INTO WM_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ  (移行年月日,企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,売上形態,ﾕｰｻﾞID,更新日付)
	SELECT @Yoyakubi,企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,売上形態,ﾕｰｻﾞID,更新日付
	FROM	M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack
	
	INSERT INTO M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ  (企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,売上形態,ﾕｰｻﾞID,更新日付)
	SELECT 企業CD,業態CD,店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,売上形態,ﾕｰｻﾞID,更新日付
	FROM	M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	DELETE M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ予約
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack
	
	DELETE M_ｻﾝﾒﾆｭｰ管理
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD
	IF @@error<>0 GoTo Error_RollBack

	--◆レコードデータの読み込み（M_ｻﾝﾒﾆｭｰ管理F）◆
	FETCH NEXT FROM csrTenpo
	INTO @KigyoCD,@TenpoCD
END

COMMIT TRANSACTION		/* コミット */

/* ●カーソルを閉じる● */
CLOSE csrTenpo

/* ●カーソルを削除● */
DEALLOCATE csrTenpo

RETURN 0

/* エラー時処理 */
Error_RollBack:

	ROLLBACK TRANSACTION
	RETURN 1



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

