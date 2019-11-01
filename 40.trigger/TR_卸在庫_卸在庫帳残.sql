SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_卸在庫_卸在庫帳残
GO


CREATE  TRIGGER TR_卸在庫_卸在庫帳残
ON 	G_卸在庫帳残F
FOR INSERT,UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_卸在庫_卸在庫帳残
■	版数		:	001
■	機能概要	:	G_卸在庫帳残F変更時のG_卸在庫Fの更新
■	備考		:
■	更新履歴	: 	2010/10/05 	新規作成 by 鈴木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

/* 変数宣言 */
DECLARE @ShiiresakiCD     int           -- 仕入先CD
DECLARE @GyoshaFoodCD     varchar(13)   -- 業者食材CD
DECLARE @ShomiKigenDate   varchar(10)   -- 賞味期限(YYYY/MM/DD)
DECLARE @LotNo            varchar(20)   -- ロット番号
DECLARE @EigyoshoCD       int           -- 営業所CD
DECLARE @KigyoCD          int           -- 企業CD
DECLARE @ZaikoKanriKubun1 int           -- 在庫管理区分1 (0:管理対象外, 1:企業単位, 2:食材単位)
DECLARE @ZaikoKanriKubun2 int           -- 在庫管理区分2 (0:営業所単位, 1:仕入先単位)

/* 変数初期化 */
SET @ShiiresakiCD     = Null
SET @GyoshaFoodCD     = ''
SET @ShomiKigenDate   = ''
SET @LotNo            = ''
SET @EigyoshoCD       = Null
SET @KigyoCD          = Null
SET @ZaikoKanriKubun1 = NULL
SET @ZaikoKanriKubun2 = NULL

/* INSERTEDテーブルからデータ取得 */
SELECT @ShiiresakiCD   = 仕入先CD
     , @GyoshaFoodCD   = 業者食材CD
     , @ShomiKigenDate = 賞味期限
     , @LotNo          = ロット番号
     , @EigyoshoCD     = 営業所CD
     , @KigyoCD        = 企業CD
FROM INSERTED

/* M_食材在庫情報_卸から在庫管理区分を取得 */
SELECT TOP 1
       @ZaikoKanriKubun1 = 在庫管理区分1
     , @ZaikoKanriKubun2 = 在庫管理区分2
  FROM M_食材在庫情報_卸
 WHERE 業者CD     = @ShiiresakiCD
   AND 業者食材CD = @GyoshaFoodCD
   AND (   企業CD = @KigyoCD
        OR 企業CD = 0)
 ORDER BY
       企業CD DESC

/* 食材単位管理の場合 ⇒ 企業CDを0にする */
IF @ZaikoKanriKubun1 = 2
    SET @KigyoCD = 0
/* 仕入先単位管理の場合 ⇒ 営業所CDを0にする */
IF @ZaikoKanriKubun2 = 1
    SET @EigyoshoCD = 0


/* 更新処理を実行 */
UPDATE G_卸在庫F
   SET 最終帳残日付 = INSERTED.年月日
  FROM G_卸在庫F
  LEFT JOIN
       INSERTED
    ON G_卸在庫F.仕入先CD   = INSERTED.仕入先CD
   AND G_卸在庫F.業者食材CD = INSERTED.業者食材CD
   AND G_卸在庫F.営業所CD   = @EigyoshoCD
   AND G_卸在庫F.企業CD     = @KigyoCD
   AND G_卸在庫F.賞味期限   = CASE WHEN IsNull(INSERTED.賞味期限, '') <> '' THEN INSERTED.賞味期限 ELSE G_卸在庫F.賞味期限 END
   AND G_卸在庫F.ﾛｯﾄ番号    = CASE WHEN IsNull(INSERTED.ﾛｯﾄ番号,  '') <> '' THEN INSERTED.ﾛｯﾄ番号  ELSE G_卸在庫F.ﾛｯﾄ番号  END
 WHERE INSERTED.仕入先CD Is Not Null

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

