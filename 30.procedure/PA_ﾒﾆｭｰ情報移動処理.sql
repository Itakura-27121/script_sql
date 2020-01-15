set ANSI_NULLS ON
set QUOTED_IDENTIFIER ON
GO
ALTER       PROCEDURE [dbo].[PA_ﾒﾆｭｰ情報移動処理]
			@DateDiff int
			,@DateEndDiff int
			,@DateEndDiff_Seisan int
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名			:	PA_ﾒﾆｭｰ情報移動処理
■	版数			:	1.0.0
■	機能概要		:	ﾒﾆｭｰ移行を行う
■	引数			:	@DateDiff 予約日から何日後に移行するか？
■	引数			:	@DateEndDiff 終了日から何日後に移行するか？
■	引数			:	@DateEndDiff_Seisan 終了日から何日後に移行するか？(生産管理用)
■	戻り値			:	@retmsg(IN)	エラーメッセージ
■	備考			:
■	更新履歴		: 2002/10/23 	新規作成 by 宮城
■	更新履歴		: 2006/09/04 Rev6.9.4 店舗ﾒﾆｭｰﾏｽﾀの項目追加に対応
■	                :                     ﾚｼﾋﾟ/店舗ﾚｼﾋﾟ/ﾒﾆｭｰ分類選択の移行処理追加 by 安倍
■	更新履歴		: 2009/06/05 Rev9.6.5 PF2次フェーズ M_ﾒﾆｭｰ価格の移動処理を追加 by 北原
■	更新履歴        : Rev 12.5.28 項目型・桁数変更（ﾒﾆｭｰCD）by tamura
■	更新履歴        : Rev 13.8.19 アイビー対応 by sato
■	更新履歴        : Rev 16.3.23 生産管理対応 by sato
■	更新履歴        : Rev 17.3.13 No.16_059 レシピPJ(調理工程表)－調理工程表利用企業はメニュー移動対象外とする  by 土井
■	更新履歴        : Rev 17.7.31 コメント化されていた M_ﾒﾆｭｰ詳細、価格の処理を復活 by tamura
■	更新履歴        : Rev 20.1.13 No.78 【保守】PA_ﾒﾆｭｰ情報移動処理(M_ﾒﾆｭｰ詳細) 軽減税率対応 by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
DECLARE @KigyoCD		numeric(8,0)
DECLARE @GyotaiCD		numeric(4,0)
DECLARE @TenpoCD		numeric(4,0)
DECLARE @TempDay		varchar(19)
DECLARE @EndDay			varchar(19)
DECLARE @EndDay_Seisan	varchar(19)
DECLARE @Yoyakubi		varchar(19)
DECLARE @MenuCD			varchar(20)
DECLARE @MenuCDX		varchar(20)
DECLARE @MakeTime		varchar(19)
DECLARE @SetteiCD1		numeric(1,0)
DECLARE @SetteiCD2	    numeric(1,0)
DECLARE @ShinkyuFlg	    numeric(1,0)
DECLARE @RecipeKubun	numeric(1,0)
SET @MakeTime = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
SET @TempDay = DATEADD(D,-@DateDiff,SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10))
SET @Yoyakubi = RIGHT('0000' + CONVERT(VARCHAR,Year(@TempDay)),4) + '/' + RIGHT('00' + CONVERT(VARCHAR,Month(@TempDay)),2) + '/' + RIGHT('00' + CONVERT(VARCHAR,Day(@TempDay)),2)
SET @TempDay = DATEADD(D,-@DateEndDiff,SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10))
SET @EndDay = RIGHT('0000' + CONVERT(VARCHAR,Year(@TempDay)),4) + '/' + RIGHT('00' + CONVERT(VARCHAR,Month(@TempDay)),2) + '/' + RIGHT('00' + CONVERT(VARCHAR,Day(@TempDay)),2)
SET @TempDay = DATEADD(D,-@DateEndDiff_Seisan,SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10))
SET @EndDay_Seisan = RIGHT('0000' + CONVERT(VARCHAR,Year(@TempDay)),4) + '/' + RIGHT('00' + CONVERT(VARCHAR,Month(@TempDay)),2) + '/' + RIGHT('00' + CONVERT(VARCHAR,Day(@TempDay)),2)

--●●●●●●●●●●●●●●●●●●●トランザクション開始●●●●●●●●●●●●●●●●●●●
BEGIN TRANSACTION	/* トランザクション */

--●●●●●●●●●●●●M_店舗レシピ移行(あわせてﾒﾆｭｰ分類選択削除)●●●●●●●●●●●●●●●
/* 新情報→旧情報への移動処理 */
DECLARE csrRecipe CURSOR FOR

/* 移行対象の店舗ﾒﾆｭｰを取得 ※新レシピが存在するメニューのみ */
SELECT 企業CD, 店舗CD, ﾒﾆｭｰCD
  FROM M_店舗ﾒﾆｭｰ
 WHERE 新予約日 <= @Yoyakubi
   AND 終了日 > @EndDay
   AND EXISTS
       (SELECT 'X'
          FROM M_店舗ﾚｼﾋﾟ 
         WHERE M_店舗ﾒﾆｭｰ.企業CD = M_店舗ﾚｼﾋﾟ.企業CD 
           AND M_店舗ﾒﾆｭｰ.店舗CD = M_店舗ﾚｼﾋﾟ.店舗CD 
           AND M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD = M_店舗ﾚｼﾋﾟ.ﾒﾆｭｰCD
           AND M_店舗ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = 0
           AND M_店舗ﾚｼﾋﾟ.新旧区分 = 2
       )
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_店舗ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

OPEN csrRecipe

FETCH NEXT FROM csrRecipe
INTO @KigyoCD, @TenpoCD, @MenuCD

/* 取得したレコード(店舗ﾒﾆｭｰ)分処理 */
WHILE @@FETCH_STATUS <> -1
BEGIN

	/* バックアップテーブルに対象レコードを保存(共通/旧/新の全ての情報を保存する) */
	INSERT INTO BK_店舗ﾚｼﾋﾟ
	     ( 作成日時, 企業CD, 店舗CD, ﾒﾆｭｰCD, ｻﾌﾞﾒﾆｭｰCD, 新旧区分, 基本食材CD, 食材CD, ﾒﾆｭｰ区分, 発注制御区分, 使用数量, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付)
	SELECT @MakeTime, 企業CD, 店舗CD, ﾒﾆｭｰCD, ｻﾌﾞﾒﾆｭｰCD, 新旧区分, 基本食材CD, 食材CD, ﾒﾆｭｰ区分, 発注制御区分, 使用数量, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付
	  FROM M_店舗ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	   AND 店舗CD = @TenpoCD
	   AND ﾒﾆｭｰCD = @MenuCD

	IF @@error <> 0 GOTO Error_RollBack
	
	SET @ShinkyuFlg=Null
	
	/* 新旧区分を取得 */
	SELECT @ShinkyuFlg = 新旧区分
	  FROM M_店舗ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	   AND 店舗CD = @TenpoCD 
	   AND ﾒﾆｭｰCD = @MenuCD
	   AND 新旧区分 = 1
	
	/* データが存在する場合は旧区分 */
	IF @ShinkyuFlg IS Not Null
		/* 旧 */
		BEGIN
			/* 店舗ﾚｼﾋﾟの旧情報を削除 */
			DELETE 
			  FROM M_店舗ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 店舗CD = @TenpoCD
			   AND ﾒﾆｭｰCD = @MenuCD
			   AND 新旧区分 = 1
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* 店舗ﾚｼﾋﾟの新情報を旧情報に移動 */
			UPDATE M_店舗ﾚｼﾋﾟ
			   SET 新旧区分 = 1
			  FROM M_店舗ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 店舗CD = @TenpoCD
			   AND ﾒﾆｭｰCD = @MenuCD
			   AND 新旧区分 = 2
			
			IF @@error <> 0 GOTO Error_RollBack
		END
	ELSE
		/* 共通 */
		BEGIN
			/* 店舗ﾚｼﾋﾟの共通情報を削除 */
			DELETE 
			  FROM M_店舗ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 店舗CD = @TenpoCD
			   AND ﾒﾆｭｰCD = @MenuCD
			   AND 新旧区分 = 0
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* 店舗ﾚｼﾋﾟの新情報を共通情報に移動 */
			UPDATE M_店舗ﾚｼﾋﾟ
			   SET 新旧区分 = 0
			  FROM M_店舗ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 店舗CD = @TenpoCD
			   AND ﾒﾆｭｰCD = @MenuCD
			   AND 新旧区分 = 2
			
			IF @@error <> 0 GOTO Error_RollBack
		END	
	
	/* 次データを読み込み */
	FETCH NEXT FROM csrRecipe
	INTO @KigyoCD, @TenpoCD, @MenuCD

END

CLOSE csrRecipe
DEALLOCATE csrRecipe

/* 終了店舗メニューの店舗レシピを削除 */
DECLARE csrRecipe CURSOR FOR

/* 移行対象の店舗メニューを取得 */
SELECT M_店舗ﾒﾆｭｰ.企業CD, 店舗CD, ﾒﾆｭｰCD
  FROM M_店舗ﾒﾆｭｰ
  LEFT JOIN MNT_生産管理ｺﾝﾄﾛｰﾙ
  ON M_店舗ﾒﾆｭｰ.企業CD = MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD
 WHERE 終了日 <= CASE WHEN MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD IS NULL THEN @EndDay ELSE @EndDay_Seisan END
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_店舗ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

OPEN csrRecipe

FETCH NEXT FROM csrRecipe
INTO @KigyoCD, @TenpoCD, @MenuCD

/* 取得したレコード(店舗ﾒﾆｭｰ)分処理 */
WHILE @@FETCH_STATUS <> -1
BEGIN

	/* バックアップテーブルに対象レコードを保存 */
	INSERT INTO BK_店舗ﾚｼﾋﾟ
	     ( 作成日時, 企業CD, 店舗CD, ﾒﾆｭｰCD, ｻﾌﾞﾒﾆｭｰCD, 新旧区分, 基本食材CD, 食材CD, ﾒﾆｭｰ区分, 発注制御区分, 使用数量, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付)
	SELECT @MakeTime, 企業CD, 店舗CD, ﾒﾆｭｰCD, ｻﾌﾞﾒﾆｭｰCD, 新旧区分, 基本食材CD, 食材CD, ﾒﾆｭｰ区分, 発注制御区分, 使用数量, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付
	  FROM M_店舗ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	   AND 店舗CD = @TenpoCD
	   AND ﾒﾆｭｰCD = @MenuCD
	
	IF @@error <> 0 GOTO Error_RollBack
	
	/* 店舗ﾚｼﾋﾟの情報を削除 */
	DELETE 
	  FROM M_店舗ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	  AND 店舗CD = @TenpoCD
	  AND ﾒﾆｭｰCD = @MenuCD
	
	IF @@error <> 0 GOTO Error_RollBack
	
	/* 関係するﾒﾆｭｰ分類選択の情報を削除 */
	DELETE 
	  FROM M_ﾒﾆｭｰ分類選択
	 WHERE 企業CD = @KigyoCD
	  AND KeyCD = @TenpoCD
	  AND Key区分 = 1
	  AND ﾒﾆｭｰCD = @MenuCD
	
	IF @@error <> 0 GOTO Error_RollBack
	
	/* 次データを読み込み */
	FETCH NEXT FROM csrRecipe
	INTO @KigyoCD, @TenpoCD, @MenuCD

END

CLOSE csrRecipe
DEALLOCATE csrRecipe

--●●●●●●●●●●●●●●M_ﾚｼﾋﾟ移行(あわせてﾒﾆｭｰ分類選択削除)●●●●●●●●●●●●●●●
DECLARE csrRecipe CURSOR FOR

/* 移行対象のﾒﾆｭｰを取得 */
SELECT DISTINCT M_ﾒﾆｭｰ.企業CD, M_ﾒﾆｭｰ.業態CD, M_ﾒﾆｭｰ.ﾒﾆｭｰCD, M_ﾒﾆｭｰ.ﾒﾆｭｰCDX, M_ﾚｼﾋﾟ.ﾚｼﾋﾟ区分
  FROM M_ﾒﾆｭｰ
 INNER JOIN
       M_ﾚｼﾋﾟ
    ON M_ﾒﾆｭｰ.企業CD = M_ﾚｼﾋﾟ.企業CD
   AND M_ﾒﾆｭｰ.業態CD = M_ﾚｼﾋﾟ.業態CD
   AND M_ﾒﾆｭｰ.ﾒﾆｭｰCD = M_ﾚｼﾋﾟ.ﾒﾆｭｰCD
   AND M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = 0
   AND M_ﾚｼﾋﾟ.新旧区分 = 2
 WHERE 新予約日 <= @Yoyakubi
   AND 終了日 > @EndDay
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

OPEN csrRecipe

FETCH NEXT FROM csrRecipe
INTO @KigyoCD, @GyotaiCD, @MenuCD, @MenuCDX, @RecipeKubun

/* 取得したレコード(ﾒﾆｭｰ)分処理 */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/* バックアップテーブルに対象レコードを保存(共通/旧/新の全ての情報を保存する) */
	INSERT INTO BK_ﾚｼﾋﾟ
	     ( 作成日時, 企業CD, 業態CD, ﾒﾆｭｰ区分, ﾒﾆｭｰCD, 新旧区分, ﾚｼﾋﾟ区分, ｻﾌﾞﾒﾆｭｰCD, 基本食材CD, 食材CD, 発注制御区分, 使用数量, 売価, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付)
	SELECT @MakeTime, 企業CD, 業態CD, ﾒﾆｭｰ区分, ﾒﾆｭｰCD, 新旧区分, ﾚｼﾋﾟ区分, ｻﾌﾞﾒﾆｭｰCD, 基本食材CD, 食材CD, 発注制御区分, 使用数量, 売価, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付
	  FROM M_ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	   AND 業態CD = @GyotaiCD
	   AND ﾒﾆｭｰCD = @MenuCDX
	   AND ﾚｼﾋﾟ区分 = @RecipeKubun
	
	IF @@error <> 0 GOTO Error_RollBack
	
	SET @ShinkyuFlg=Null
	
	/* 新旧区分を取得 */
	SELECT @ShinkyuFlg = 新旧区分
	  FROM M_ﾚｼﾋﾟ
	 WHERE 企業CD = @KigyoCD
	   AND 業態CD = @GyotaiCD 
	   AND ﾒﾆｭｰCD = @MenuCDX
	   AND ﾚｼﾋﾟ区分 = @RecipeKubun
	   AND 新旧区分 = 1
	
	/* データが存在する場合は旧区分 */
	IF @ShinkyuFlg IS Not Null
		/* 旧 */
		BEGIN
			/* ﾚｼﾋﾟの旧情報を削除 */
			DELETE 
			  FROM M_ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 業態CD = @GyotaiCD
			   AND ﾒﾆｭｰCD = @MenuCDX
			   AND ﾚｼﾋﾟ区分 = @RecipeKubun
			   AND 新旧区分 = 1
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* ﾚｼﾋﾟの新情報を旧情報に移動 */
			UPDATE M_ﾚｼﾋﾟ
			   SET 新旧区分 = 1
			  FROM M_ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 業態CD = @GyotaiCD
			   AND ﾒﾆｭｰCD = @MenuCDX
			   AND ﾚｼﾋﾟ区分 = @RecipeKubun
			   AND 新旧区分 = 2
			
			IF @@error <> 0 GOTO Error_RollBack
		END
		
	ELSE
		/* 共通 */
		BEGIN
			/* ﾚｼﾋﾟの共通情報を削除 */
			DELETE 
			  FROM M_ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 業態CD = @GyotaiCD
			   AND ﾒﾆｭｰCD = @MenuCDX
			   AND ﾚｼﾋﾟ区分 = @RecipeKubun
			   AND 新旧区分 = 0
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* ﾚｼﾋﾟの新情報を共通情報に移動 */
			UPDATE M_ﾚｼﾋﾟ
			   SET 新旧区分 = 0
			  FROM M_ﾚｼﾋﾟ
			 WHERE 企業CD = @KigyoCD
			   AND 業態CD = @GyotaiCD
			   AND ﾒﾆｭｰCD = @MenuCDX
			   AND ﾚｼﾋﾟ区分 = @RecipeKubun
			   AND 新旧区分 = 2
			
			IF @@error <> 0 GOTO Error_RollBack
		END	
	
	/* 次データを読み込み */
	FETCH NEXT FROM csrRecipe
	INTO @KigyoCD, @GyotaiCD, @MenuCD, @MenuCDX, @RecipeKubun

END

CLOSE csrRecipe
DEALLOCATE csrRecipe

/* 終了ﾒﾆｭｰのﾚｼﾋﾟを削除 */
DECLARE csrRecipe CURSOR FOR

/* 移行対象のﾒﾆｭｰを取得 */
select M_ﾒﾆｭｰ.企業CD, 業態CD, ﾒﾆｭｰCD, ﾒﾆｭｰCDX 
from M_ﾒﾆｭｰ 
LEFT JOIN MNT_生産管理ｺﾝﾄﾛｰﾙ
ON M_ﾒﾆｭｰ.企業CD = MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD
where 終了日 <= CASE WHEN MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD IS NULL THEN @EndDay ELSE @EndDay_Seisan END
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

OPEN csrRecipe

FETCH NEXT FROM csrRecipe
INTO @KigyoCD, @GyotaiCD, @MenuCD, @MenuCDX

/* 取得したレコード(ﾒﾆｭｰ)分処理 */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/* バックアップテーブルに対象レコードを保存 */
	insert into BK_ﾚｼﾋﾟ (作成日時, 企業CD, 業態CD, ﾒﾆｭｰ区分, ﾒﾆｭｰCD, 新旧区分, ﾚｼﾋﾟ区分, ｻﾌﾞﾒﾆｭｰCD
					, 基本食材CD, 食材CD, 発注制御区分, 使用数量, 売価, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付)
	select @MakeTime, 企業CD, 業態CD, ﾒﾆｭｰ区分, ﾒﾆｭｰCD, 新旧区分, ﾚｼﾋﾟ区分, ｻﾌﾞﾒﾆｭｰCD
		, 基本食材CD, 食材CD, 発注制御区分, 使用数量, 売価, ﾚｼﾋﾟ登録数, ﾚｼﾋﾟ登録数使用数量, ﾕｰｻﾞID, 更新日付
	from M_ﾚｼﾋﾟ
	where 企業CD = @KigyoCD and 業態CD = @GyotaiCD and ﾒﾆｭｰCD = @MenuCDX

	IF @@error <> 0 GOTO Error_RollBack

	/* ﾚｼﾋﾟの情報を削除 */
	delete from M_ﾚｼﾋﾟ
	where 企業CD = @KigyoCD and 業態CD = @GyotaiCD and ﾒﾆｭｰCD = @MenuCDX

	IF @@error <> 0 GOTO Error_RollBack

	/* 関係するﾒﾆｭｰ分類選択の情報を削除 */
	delete from M_ﾒﾆｭｰ分類選択
	where 企業CD = @KigyoCD and KeyCD = @GyotaiCD and Key区分 = 0 and ﾒﾆｭｰCD = @MenuCD

	IF @@error <> 0 GOTO Error_RollBack

	/* 次データを読み込み */
	FETCH NEXT FROM csrRecipe
	INTO @KigyoCD, @GyotaiCD, @MenuCD, @MenuCDX
END

CLOSE csrRecipe
DEALLOCATE csrRecipe

--●●●●●●●●●●●●●●●●●●●M_メニュー移行●●●●●●●●●●●●●●●●●●●●●
--◆M_ﾒﾆｭｰカーソル定義◆
DECLARE csrMenu CURSOR  FOR

SELECT 企業CD, 業態CD, ﾒﾆｭｰCD
  FROM M_ﾒﾆｭｰ
 WHERE 新予約日 <= @Yoyakubi
   AND 終了日 > @EndDay
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

--◆カーソルのオープン◆
OPEN csrMenu

--◆レコードデータの読み込み（M_ﾒﾆｭｰ）◆
FETCH NEXT FROM csrMenu
INTO @KigyoCD,@GyotaiCD,@MenuCD


--◆取得レコード数分繰り返す（ﾒﾆｭｰCD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN
	--dbo.M_ﾒﾆｭｰ
	INSERT INTO BK_ﾒﾆｭｰ  (作成日時,企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,ﾒﾆｭｰ部門CD,売価,発注ﾘｰﾄﾞﾀｲﾑ,原価,原価率,ABC区分,消費税区分,
				      終了日,予約日,新予約日,新ﾒﾆｭｰ名称,新ﾒﾆｭｰ部門CD,新売価,新発注ﾘｰﾄﾞﾀｲﾑ,新原価,新原価率,新ABC区分,新消費税区分,ﾕｰｻﾞID,更新日付)
	SELECT @MakeTime,企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,ﾒﾆｭｰ部門CD,売価,発注ﾘｰﾄﾞﾀｲﾑ,原価,原価率,ABC区分,消費税区分
			,終了日,予約日,新予約日,新ﾒﾆｭｰ名称,新ﾒﾆｭｰ部門CD,新売価,新発注ﾘｰﾄﾞﾀｲﾑ,新原価,新原価率,新ABC区分,新消費税区分,ﾕｰｻﾞID,更新日付
	FROM	M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack
	
	UPDATE M_ﾒﾆｭｰ SET 予約日 =新予約日,
				  ﾒﾆｭｰ名称 = 新ﾒﾆｭｰ名称,
				  ﾒﾆｭｰ部門CD = 新ﾒﾆｭｰ部門CD,
				  売価 = 新売価,
				  発注ﾘｰﾄﾞﾀｲﾑ = 新発注ﾘｰﾄﾞﾀｲﾑ,
				  原価 = 新原価,
				  原価率 = 新原価率,
				  ABC区分 = 新ABC区分,
				  消費税区分 = 新消費税区分
	from M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	UPDATE M_ﾒﾆｭｰ SET 
				  新予約日 = '9999/99/99',
				  新ﾒﾆｭｰ名称=NULL,
				  新ﾒﾆｭｰ部門CD=NULL,
				  新売価=NULL,
				  新発注ﾘｰﾄﾞﾀｲﾑ=NULL,
				  新原価=NULL,
				  新原価率=NULL,
				  新ABC区分=NULL,
				  新消費税区分=NULL
	from M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	/* 旧売価がNULLに更新されるものものは削除 */
	DELETE FROM M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD AND 売価 IS NULL
	IF @@error<>0 GOTO Error_RollBack

	--◆レコードデータの読み込み（M_ﾒﾆｭｰ）◆
	FETCH NEXT FROM csrMenu
	INTO @KigyoCD,@GyotaiCD,@MenuCD
END


/* ●カーソルを閉じる● */
CLOSE csrMenu

/* ●カーソルを削除● */
DEALLOCATE csrMenu

--●●●●●●●●●●●●●●●●●●●M_メニュー終了●●●●●●●●●●●●●●●●●●●●●
--◆M_ﾒﾆｭｰカーソル定義◆
DECLARE csrMenu CURSOR  FOR

SELECT M_ﾒﾆｭｰ.企業CD, 業態CD, ﾒﾆｭｰCD
  FROM M_ﾒﾆｭｰ
  LEFT JOIN MNT_生産管理ｺﾝﾄﾛｰﾙ
  ON M_ﾒﾆｭｰ.企業CD = MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD
 WHERE 終了日 <= CASE WHEN MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD IS NULL THEN @EndDay ELSE @EndDay_Seisan END
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

--◆カーソルのオープン◆
OPEN csrMenu

--◆レコードデータの読み込み（M_ﾒﾆｭｰ）◆
FETCH NEXT FROM csrMenu
INTO @KigyoCD,@GyotaiCD,@MenuCD


--◆取得レコード数分繰り返す（ﾒﾆｭｰCD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN
	--dbo.M_ﾒﾆｭｰ
	INSERT INTO BK_ﾒﾆｭｰ  (作成日時,企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,ﾒﾆｭｰ部門CD,売価,発注ﾘｰﾄﾞﾀｲﾑ,原価,原価率,ABC区分,消費税区分,
				      終了日,予約日,新予約日,新ﾒﾆｭｰ名称,新ﾒﾆｭｰ部門CD,新売価,新発注ﾘｰﾄﾞﾀｲﾑ,新原価,新原価率,新ABC区分,新消費税区分,ﾕｰｻﾞID,更新日付)
	SELECT @MakeTime,企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰCDX,ﾒﾆｭｰ名称,ﾒﾆｭｰ部門CD,売価,発注ﾘｰﾄﾞﾀｲﾑ,原価,原価率,ABC区分,消費税区分,
			終了日,予約日,新予約日,新ﾒﾆｭｰ名称,新ﾒﾆｭｰ部門CD,新売価,新発注ﾘｰﾄﾞﾀｲﾑ,新原価,新原価率,新ABC区分,新消費税区分,ﾕｰｻﾞID,更新日付
	FROM	M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack
	
	DELETE M_ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	--◆レコードデータの読み込み（M_ﾒﾆｭｰ）◆
	FETCH NEXT FROM csrMenu
	INTO @KigyoCD,@GyotaiCD,@MenuCD
END

/* ●カーソルを閉じる● */
CLOSE csrMenu

/* ●カーソルを削除● */
DEALLOCATE csrMenu

--●●●●●●●●●●●●●●●●●●●M_店舗メニュー移行●●●●●●●●●●●●●●●●●●●●●
--◆M_店舗ﾒﾆｭｰカーソル定義◆
DECLARE csrMenu CURSOR  FOR

SELECT 企業CD, 店舗CD, ﾒﾆｭｰCD
  FROM M_店舗ﾒﾆｭｰ
 WHERE 新予約日 <= @Yoyakubi
   AND 終了日 > @EndDay
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_店舗ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

--◆カーソルのオープン◆
OPEN csrMenu

--◆レコードデータの読み込み（M_店舗ﾒﾆｭｰ）◆
FETCH NEXT FROM csrMenu
INTO @KigyoCD,@TenpoCD,@MenuCD


--◆取得レコード数分繰り返す（ﾒﾆｭｰCD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN
	--dbo.M_店舗ﾒﾆｭｰ
	INSERT INTO BK_店舗ﾒﾆｭｰ  (作成日時,企業CD,業態CD,店舗CD,ﾒﾆｭｰCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ名称,売価,原価,原価率,発注ﾘｰﾄﾞﾀｲﾑ,消費税区分,終了日,予約日
							,新予約日,新ﾒﾆｭｰ部門CD,新ﾒﾆｭｰ名称,新売価,新原価,新原価率,新発注ﾘｰﾄﾞﾀｲﾑ,新消費税区分,ﾕｰｻﾞID,更新日付)
	SELECT @MakeTime,企業CD,業態CD,店舗CD,ﾒﾆｭｰCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ名称,売価,原価,原価率,発注ﾘｰﾄﾞﾀｲﾑ,消費税区分,終了日,予約日
			,新予約日,新ﾒﾆｭｰ部門CD,新ﾒﾆｭｰ名称,新売価,新原価,新原価率,新発注ﾘｰﾄﾞﾀｲﾑ,新消費税区分,ﾕｰｻﾞID,更新日付
	FROM	M_店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack
	
	UPDATE M_店舗ﾒﾆｭｰ SET 予約日 = 新予約日,
				  ﾒﾆｭｰ名称 = 新ﾒﾆｭｰ名称,
				  ﾒﾆｭｰ部門CD = 新ﾒﾆｭｰ部門CD,
				  売価 = 新売価,
				  原価 = 新原価,
				  原価率 = 新原価率,
				  発注ﾘｰﾄﾞﾀｲﾑ = 新発注ﾘｰﾄﾞﾀｲﾑ,
				  消費税区分 = 新消費税区分
	from M_店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	UPDATE M_店舗ﾒﾆｭｰ SET 
				   新予約日 = '9999/99/99',
				   新ﾒﾆｭｰ名称=NULL,
				   新ﾒﾆｭｰ部門CD=NULL,
				   新売価=NULL,
				   新原価=NULL,
				   新原価率=NULL,
				   新発注ﾘｰﾄﾞﾀｲﾑ=0,
				   新消費税区分=0
	from M_店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	--◆レコードデータの読み込み◆
	FETCH NEXT FROM csrMenu
	INTO @KigyoCD,@TenpoCD,@MenuCD
END


/* ●カーソルを閉じる● */
CLOSE csrMenu

/* ●カーソルを削除● */
DEALLOCATE csrMenu

--●●●●●●●●●●●●●●●●●●●M_店舗メニュー終了●●●●●●●●●●●●●●●●●●●●●
--◆M_ﾒﾆｭｰカーソル定義◆
DECLARE csrMenu CURSOR  FOR

SELECT M_店舗ﾒﾆｭｰ.企業CD, 店舗CD, ﾒﾆｭｰCD
  FROM M_店舗ﾒﾆｭｰ
  LEFT JOIN MNT_生産管理ｺﾝﾄﾛｰﾙ
  ON M_店舗ﾒﾆｭｰ.企業CD = MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD
 WHERE 終了日 <= CASE WHEN MNT_生産管理ｺﾝﾄﾛｰﾙ.企業CD IS NULL THEN @EndDay ELSE @EndDay_Seisan END
   AND NOT EXISTS
       (SELECT * FROM M_ﾚｼﾋﾟ基本設定 WHERE 企業CD=M_店舗ﾒﾆｭｰ.企業CD AND 調理工程表使用区分=1)

--◆カーソルのオープン◆
OPEN csrMenu

--◆レコードデータの読み込み（M_店舗ﾒﾆｭｰ）◆
FETCH NEXT FROM csrMenu
INTO @KigyoCD,@TenpoCD,@MenuCD


--◆取得レコード数分繰り返す（ﾒﾆｭｰCD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN
	--dbo.M_店舗ﾒﾆｭｰ
	INSERT INTO BK_店舗ﾒﾆｭｰ  (作成日時,企業CD,業態CD,店舗CD,ﾒﾆｭｰCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ名称,売価,原価,原価率,発注ﾘｰﾄﾞﾀｲﾑ,消費税区分,終了日,予約日
							,新予約日,新ﾒﾆｭｰ部門CD,新ﾒﾆｭｰ名称,新売価,新原価,新原価率,新発注ﾘｰﾄﾞﾀｲﾑ,新消費税区分,ﾕｰｻﾞID,更新日付)
	SELECT @MakeTime,企業CD,業態CD,店舗CD,ﾒﾆｭｰCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰ名称,売価,原価,原価率,発注ﾘｰﾄﾞﾀｲﾑ,消費税区分,終了日,予約日
			,新予約日,新ﾒﾆｭｰ部門CD,新ﾒﾆｭｰ名称,新売価,新原価,新原価率,新発注ﾘｰﾄﾞﾀｲﾑ,新消費税区分,ﾕｰｻﾞID,更新日付
	FROM	M_店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack
	
	DELETE M_店舗ﾒﾆｭｰ
	WHERE 企業CD = @KigyoCD AND 店舗CD = @TenpoCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	--◆レコードデータの読み込み◆
	FETCH NEXT FROM csrMenu
	INTO @KigyoCD,@TenpoCD,@MenuCD
END


/* ●カーソルを閉じる● */
CLOSE csrMenu

/* ●カーソルを削除● */
DEALLOCATE csrMenu


--2009/06/05 add kita start
--●●●●●●●●●●●●●●●●●●●M_ﾒﾆｭｰ詳細移行●●●●●●●●●●●●●●●●●●●●●
--■M_ﾒﾆｭｰ詳細カーソル定義■
DECLARE csrMenuDetails CURSOR  FOR

	SELECT 
		M_ﾒﾆｭｰ詳細.企業CD,
		M_ﾒﾆｭｰ詳細.業態CD,
		M_ﾒﾆｭｰ詳細.ﾒﾆｭｰCD
	FROM M_ﾒﾆｭｰ詳細
	LEFT JOIN M_ﾒﾆｭｰ価格 ON 
		M_ﾒﾆｭｰ詳細.企業CD = M_ﾒﾆｭｰ価格.企業CD AND 
		M_ﾒﾆｭｰ詳細.業態CD = M_ﾒﾆｭｰ価格.業態CD AND
		M_ﾒﾆｭｰ詳細.ﾒﾆｭｰCD = M_ﾒﾆｭｰ価格.ﾒﾆｭｰCD 
	WHERE 予約日 <= @Yoyakubi

--■カーソルのオープン■
OPEN csrMenuDetails

--■レコードデータの読み込み（M_ﾒﾆｭｰ詳細/M_ﾒﾆｭｰ価格）■
FETCH NEXT FROM csrMenuDetails
INTO @KigyoCD, @GyotaiCD, @MenuCD

--■取得レコード数分繰り返す（ﾒﾆｭｰCD分）■
WHILE @@FETCH_STATUS <> -1

BEGIN
	
	UPDATE M_ﾒﾆｭｰ価格 
	SET
		売価 = 新売価,
		原価 = 新原価,
		原価率 = 新原価率,
		消費税区分 = 新消費税区分,
		新売価 = NULL,
		新原価 = NULL,
		新原価率 = NULL,
		新消費税区分 = NULL
	FROM M_ﾒﾆｭｰ価格
	WHERE 
		企業CD = @KigyoCD AND 
		業態CD = @GyotaiCD AND 
		ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	/* 旧売価がNULLに更新されるものものは削除 */
	DELETE FROM M_ﾒﾆｭｰ価格
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD AND 売価 IS NULL
	IF @@error<>0 GOTO Error_RollBack

	UPDATE M_ﾒﾆｭｰ詳細 
	SET 予約日 = '9999/99/99'
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack
	
	--■レコードデータの読み込み■
	FETCH NEXT FROM csrMenuDetails
	INTO @KigyoCD, @GyotaiCD, @MenuCD

END

--■カーソルを閉じる■
CLOSE csrMenuDetails

--■カーソルを削除■
DEALLOCATE csrMenuDetails

--●●●●●●●●●●●●●●●●●●●M_ﾒﾆｭｰ詳細終了●●●●●●●●●●●●●●●●●●●●●
--■M_ﾒﾆｭｰ詳細カーソル定義■
DECLARE csrMenuDetails CURSOR  FOR

	SELECT 企業CD,業態CD,ﾒﾆｭｰCD FROM M_ﾒﾆｭｰ詳細 WHERE 終了日 <= @EndDay

--■カーソルのオープン■
OPEN csrMenuDetails

--■レコードデータの読み込み（M_ﾒﾆｭｰ詳細）■
FETCH NEXT FROM csrMenuDetails
INTO @KigyoCD, @GyotaiCD, @MenuCD

--■取得レコード数分繰り返す（ﾒﾆｭｰCD分）■
WHILE @@FETCH_STATUS <> -1

BEGIN
	
	INSERT INTO BK_ﾒﾆｭｰ詳細
		(企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,ｶﾅ名称,開始日,終了日, 
		ﾒﾆｭｰ部門CD,商品情報,Button_Color,予約日,ﾕｰｻﾞID,更新日付,
		新消費税率区分開始日,消費税率区分,新消費税率区分) 
	SELECT 企業CD,業態CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,ｶﾅ名称,開始日,終了日, 
		ﾒﾆｭｰ部門CD,商品情報,Button_Color,予約日,ﾕｰｻﾞID,更新日付,
		新消費税率区分開始日,消費税率区分,新消費税率区分  FROM M_ﾒﾆｭｰ詳細
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	/* 2009/08/20 削除処理をｺﾒﾝﾄ by doi Start */
--	DELETE M_ﾒﾆｭｰ詳細
--	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
--	IF @@error<>0 GOTO Error_RollBack
    /* ここまで */

	INSERT INTO BK_ﾒﾆｭｰ価格
		(企業CD,業態CD,ﾒﾆｭｰCD,設定CD1,設定CD2,売価,原価,原価率,消費税区分, 
		新売価,新原価,新原価率,新消費税区分,ﾕｰｻﾞID,更新日付) 
	SELECT * FROM M_ﾒﾆｭｰ価格
	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
	IF @@error<>0 GOTO Error_RollBack

	/* 2009/08/20 削除処理をｺﾒﾝﾄ by doi Start */
--	DELETE M_ﾒﾆｭｰ価格
--	WHERE 企業CD = @KigyoCD AND 業態CD = @GyotaiCD AND ﾒﾆｭｰCD = @MenuCD
--	IF @@error<>0 GOTO Error_RollBack
    /* ここまで */

	--■レコードデータの読み込み■
	FETCH NEXT FROM csrMenuDetails
	INTO @KigyoCD, @GyotaiCD, @MenuCD

END 

--■カーソルを閉じる■
CLOSE csrMenuDetails

--■カーソルを削除■
DEALLOCATE csrMenuDetails
--2009/06/05 add kita end

--●●●●●●●●●●●●●●●●●●●●●●コミット●●●●●●●●●●●●●●●●●●●●●●●●
COMMIT TRANSACTION		/* コミット */

RETURN 0

/* エラー時処理 */
Error_RollBack:

	ROLLBACK TRANSACTION
	RETURN 1

