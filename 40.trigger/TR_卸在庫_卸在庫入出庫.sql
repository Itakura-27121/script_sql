SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_卸在庫_卸在庫入出庫
GO


CREATE  TRIGGER TR_卸在庫_卸在庫入出庫
ON 	G_卸在庫入出庫F
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_卸在庫_卸在庫入出庫
■	版数		:	001
■	機能概要	:	G_卸在庫入出庫F変更時のG_卸在庫Fの登録・更新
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
DECLARE @DataCount        int           -- G_卸在庫Fのデータ件数
DECLARE @varSysDate       varchar(19)   -- ｼｽﾃﾑ日付
DECLARE @ZaikoKanriKubun1 int           -- 在庫管理区分1 (0:管理対象外, 1:企業単位, 2:食材単位)
DECLARE @ZaikoKanriKubun2 int           -- 在庫管理区分2 (0:営業所単位, 1:仕入先単位)


/*********************************************
        INSERTEDテーブルによる処理
**********************************************/

/* 変数初期化 */
SET @ShiiresakiCD     = Null
SET @GyoshaFoodCD     = ''
SET @ShomiKigenDate   = ''
SET @LotNo            = ''
SET @EigyoshoCD       = Null
SET @KigyoCD          = Null
SET @DataCount        = Null
SET @varSysDate       = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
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

/* INSERTEDデータが存在する場合のみ以下の処理を実行 */
IF @KigyoCD Is Not Null 
BEGIN
    
    /* 食材管理方法の取得 */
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
    
    /* G_卸在庫Fのデータ存在チェック */
    SELECT @DataCount = COUNT(*)
      FROM G_卸在庫F
     WHERE 仕入先CD   = @ShiiresakiCD
       AND 業者食材CD = @GyoshaFoodCD
       AND 賞味期限   = @ShomiKigenDate
       AND ロット番号 = @LotNo
       AND 営業所CD   = @EigyoshoCD
       AND 企業CD     = @KigyoCD
    
    
    IF @DataCount = 0
    BEGIN
        /* G_卸在庫Fが存在しない場合 */
        INSERT INTO G_卸在庫F
             ( 仕入先CD
             , 業者食材CD
             , 賞味期限
             , ロット番号
             , 営業所CD
             , 企業CD
             , 入庫数
             , 出庫数
             , 帳残調整数
             , 理論残
             , 最終帳残日付
             , 最古入庫日
             , ﾕｰｻﾞID
             , 更新日付 )
        SELECT INSERTED.仕入先CD
             , INSERTED.業者食材CD
             , INSERTED.賞味期限
             , INSERTED.ロット番号
             , @EigyoshoCD
             , @KigyoCD
             , CASE WHEN INSERTED.ﾃﾞｰﾀ種別 = 'N' AND INSERTED.ﾃﾞｰﾀ区分 <> 4 THEN INSERTED.数量 ELSE 0 END
             , CASE WHEN INSERTED.ﾃﾞｰﾀ種別 = 'S' AND INSERTED.ﾃﾞｰﾀ区分 <> 4 THEN INSERTED.数量 ELSE 0 END
             , CASE WHEN                             INSERTED.ﾃﾞｰﾀ区分 =  4 THEN INSERTED.数量 ELSE 0 END
             , INSERTED.数量
             , ''
             , CASE WHEN INSERTED.ﾃﾞｰﾀ種別 = 'N' THEN INSERTED.年月日 ELSE '' END
             , 'system'
             , @varSysDate
          FROM INSERTED
    END
    ELSE
    BEGIN
        /* G_卸在庫Fが存在する場合 */
        UPDATE G_卸在庫F
           SET 入庫数       = 入庫数     + CASE WHEN INSERTED.ﾃﾞｰﾀ種別 = 'N' AND INSERTED.ﾃﾞｰﾀ区分 <> 4 THEN INSERTED.数量 ELSE 0 END
             , 出庫数       = 出庫数     + CASE WHEN INSERTED.ﾃﾞｰﾀ種別 = 'S' AND INSERTED.ﾃﾞｰﾀ区分 <> 4 THEN INSERTED.数量 ELSE 0 END
             , 帳残調整数   = 帳残調整数 + CASE WHEN                             INSERTED.ﾃﾞｰﾀ区分 =  4 THEN INSERTED.数量 ELSE 0 END
             , 理論残       = 理論残     + INSERTED.数量
             , ﾕｰｻﾞID       = 'system'
             , 更新日付     = @varSysDate
          FROM G_卸在庫F
          LEFT JOIN
               INSERTED
            ON G_卸在庫F.仕入先CD   = INSERTED.仕入先CD
           AND G_卸在庫F.業者食材CD = INSERTED.業者食材CD
           AND G_卸在庫F.賞味期限   = INSERTED.賞味期限
           AND G_卸在庫F.ロット番号 = INSERTED.ロット番号
           AND G_卸在庫F.営業所CD   = @EigyoshoCD
           AND G_卸在庫F.企業CD     = @KigyoCD
         WHERE INSERTED.企業CD Is Not Null
    END
    
END


/*********************************************
        DELETEDテーブルによる処理
**********************************************/

/* 変数初期化 */
SET @KigyoCD        = Null
SET @ShiiresakiCD   = Null
SET @EigyoshoCD     = Null
SET @GyoshaFoodCD   = ''
SET @ShomiKigenDate = ''
SET @LotNo          = ''
SET @DataCount      = Null
SET @ZaikoKanriKubun1 = NULL
SET @ZaikoKanriKubun2 = NULL

/* DELETEDテーブルからデータ取得 */
SELECT @ShiiresakiCD   = 仕入先CD
     , @GyoshaFoodCD   = 業者食材CD
     , @ShomiKigenDate = 賞味期限
     , @LotNo          = ロット番号
     , @EigyoshoCD     = 営業所CD
     , @KigyoCD        = 企業CD
FROM DELETED

/* DELETEデータが存在する場合のみ以下の処理を実行 */
IF @KigyoCD Is Not Null 
BEGIN
    
    /* 食材管理方法の取得 */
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
    
    /* G_卸在庫Fのデータ存在チェック*/
    SELECT @DataCount = COUNT(*)
      FROM G_卸在庫F
     WHERE 企業CD     = @KigyoCD
       AND 仕入先CD   = @ShiiresakiCD
       
       AND 業者食材CD = @GyoshaFoodCD
       AND 賞味期限   = @ShomiKigenDate
       AND ロット番号 = @LotNo
       AND 営業所CD   = @EigyoshoCD
    
    IF @DataCount <> 0
    BEGIN
        /* G_卸在庫Fが存在する場合 */
        UPDATE G_卸在庫F
           SET 入庫数       = 入庫数     - CASE WHEN DELETED.ﾃﾞｰﾀ種別 = 'N' AND DELETED.ﾃﾞｰﾀ区分 <> 4 THEN DELETED.数量 ELSE 0 END
             , 出庫数       = 出庫数     - CASE WHEN DELETED.ﾃﾞｰﾀ種別 = 'S' AND DELETED.ﾃﾞｰﾀ区分 <> 4 THEN DELETED.数量 ELSE 0 END
             , 帳残調整数   = 帳残調整数 - CASE WHEN                            DELETED.ﾃﾞｰﾀ区分 =  4 THEN DELETED.数量 ELSE 0 END
             , 理論残       = 理論残     - DELETED.数量
             , ﾕｰｻﾞID       = 'system'
             , 更新日付     = @varSysDate
          FROM G_卸在庫F
          LEFT JOIN
               DELETED
            ON G_卸在庫F.企業CD     = @KigyoCD
           AND G_卸在庫F.仕入先CD   = DELETED.仕入先CD
           AND G_卸在庫F.営業所CD   = @EigyoshoCD
           AND G_卸在庫F.業者食材CD = DELETED.業者食材CD
           AND G_卸在庫F.賞味期限   = DELETED.賞味期限
           AND G_卸在庫F.ロット番号 = DELETED.ロット番号
         WHERE DELETED.企業CD Is Not Null
    END
    
END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

