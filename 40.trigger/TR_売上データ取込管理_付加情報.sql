USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_売上ﾃﾞｰﾀ取込管理_付加情報]    Script Date: 2016/07/14 21:54:38 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込管理_付加情報]
GO

CREATE TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込管理_付加情報]
ON   [dbo].[M_売上ﾃﾞｰﾀ取込管理_付加情報]
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名    :  TR_売上ﾃﾞｰﾀ取込管理_付加情報
■  機能概要  :  ①M_売上ﾃﾞｰﾀ取込管理_付加情報の履歴保持対応
■            :  ②全店設定(店舗CD=0)の設定内容（ﾌﾗｸﾞ系項目）を全店準拠設定の店舗に反映
■  備考      :
■  更新履歴  :  2015/12/22   新規作成 by 八太
■            :  2017/5/11    No.16_099 売上速報対応（ASPIT標準）(s-597) by 吉村み
■            :  Rev 17.11.21 No.17_067 TEC_POS サーバ優先時の仕様変更(s-721) by 吉村み
■            :  Rev 19.8.22  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int


/*==========================
	①履歴テーブルの登録
==========================*/

  SET @Kigyo = Null
  
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.企業CD  = INSERTED.企業CD
    AND DELETED.店舗CD  = INSERTED.店舗CD
    AND DELETED.POS種別 = INSERTED.POS種別
  WHERE
       DELETED.[企業CD]                <> INSERTED.[企業CD]    
    OR DELETED.[店舗CD]                <> INSERTED.[店舗CD]    
    OR DELETED.[POS種別]               <> INSERTED.[POS種別]   
    OR DELETED.[ﾒｰｶｰCD]                <> INSERTED.[ﾒｰｶｰCD]    
    OR DELETED.[POS機種名]             <> INSERTED.[POS機種名] 
    OR DELETED.[経路CD]                <> INSERTED.[経路CD]    
    OR DELETED.[ﾛｸﾞｲﾝID]               <> INSERTED.[ﾛｸﾞｲﾝID]   
    OR DELETED.[ﾊﾟｽﾜｰﾄﾞ]               <> INSERTED.[ﾊﾟｽﾜｰﾄﾞ]   
    OR DELETED.[ﾌｫﾙﾀﾞﾊﾟｽ]              <> INSERTED.[ﾌｫﾙﾀﾞﾊﾟｽ]  
    OR DELETED.[店舗説明]              <> INSERTED.[店舗説明]  
    OR DELETED.[集信終了日]            <> INSERTED.[集信終了日]
	OR DELETED.[速報ﾃﾞｰﾀ受信ﾊﾟｽ]       <> INSERTED.[速報ﾃﾞｰﾀ受信ﾊﾟｽ]
	OR DELETED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系] <> INSERTED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系]
	OR DELETED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称] <> INSERTED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称]
	OR DELETED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価]     <> INSERTED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価]
	OR DELETED.[税種類設定ﾌﾗｸﾞ]        <> INSERTED.[税種類設定ﾌﾗｸﾞ]
	OR DELETED.[新税種類開始日]        <> INSERTED.[新税種類開始日]
    OR DELETED.[ﾕｰｻﾞID]                <> INSERTED.[ﾕｰｻﾞID]    
    OR DELETED.[更新日付]              <> INSERTED.[更新日付]
	OR INSERTED.[企業CD] IS NULL
  
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO M_履歴_売上ﾃﾞｰﾀ取込管理_付加情報
    (  
        [企業CD]
      , [店舗CD]
      , [POS種別]
      , [ﾒｰｶｰCD]
      , [POS機種名]
      , [経路CD]
      , [ﾛｸﾞｲﾝID]
      , [ﾊﾟｽﾜｰﾄﾞ]
      , [ﾌｫﾙﾀﾞﾊﾟｽ]
      , [店舗説明]
      , [集信終了日]
	  , [速報ﾃﾞｰﾀ受信ﾊﾟｽ]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価]
      , [税種類設定ﾌﾗｸﾞ]
      , [新税種類開始日]
      , [ﾕｰｻﾞID]
      , [更新日付]
    )
    SELECT
        [企業CD]
      , [店舗CD]
      , [POS種別]
      , [ﾒｰｶｰCD]
      , [POS機種名]
      , [経路CD]
      , [ﾛｸﾞｲﾝID]
      , [ﾊﾟｽﾜｰﾄﾞ]
      , [ﾌｫﾙﾀﾞﾊﾟｽ]
      , [店舗説明]
      , [集信終了日]
	  , [速報ﾃﾞｰﾀ受信ﾊﾟｽ]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称]
	  , [ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価]
      , [税種類設定ﾌﾗｸﾞ]
      , [新税種類開始日]
      , [ﾕｰｻﾞID]
      , [更新日付]
    FROM DELETED
  END


/*==================================
	②全店準拠設定店舗の設定反映
==================================*/

	/* 全店設定ができるPOSの全店設定を変更しているか判断 */
	SET @Kigyo = NULL

	SELECT
	  @Kigyo = INSERTED.企業CD
	FROM
	  INSERTED
	  INNER JOIN MNT_売上データ取込ﾌｫｰﾏｯﾄ WITH(NOLOCK)
	  ON INSERTED.POS種別 = MNT_売上データ取込ﾌｫｰﾏｯﾄ.POS種別
	WHERE
	  INSERTED.店舗CD = 0
	  AND MNT_売上データ取込ﾌｫｰﾏｯﾄ.全店設定使用可ﾌﾗｸﾞ = 1

	/* 全店準拠の店舗に対して全店設定の内容を反映 */
	IF @Kigyo IS NOT NULL
		BEGIN
	        UPDATE M_売上データ取込管理_付加情報
	        SET
			  ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系 = INSERTED.ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系
	          , ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称 = INSERTED.ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称
	          , ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価 = INSERTED.ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価
	        FROM INSERTED
	        WHERE M_売上データ取込管理_付加情報.企業CD = INSERTED.企業CD
	        AND M_売上データ取込管理_付加情報.店舗CD <> 0
	        AND M_売上データ取込管理_付加情報.POS種別 = INSERTED.POS種別
	        AND NOT EXISTS (
	        	SELECT * FROM M_売上データ取込管理 WITH(NOLOCK)
	        	WHERE M_売上データ取込管理.企業CD =  M_売上データ取込管理_付加情報.企業CD
	        	  AND M_売上データ取込管理.店舗CD =  M_売上データ取込管理_付加情報.店舗CD
	        	  AND M_売上データ取込管理.POS種別 = M_売上データ取込管理_付加情報.POS種別
	        )
	        AND NOT EXISTS (
	        	SELECT * FROM M_NECIﾃﾞｰﾀ取込管理 WITH(NOLOCK)
	        	WHERE M_NECIﾃﾞｰﾀ取込管理.企業CD =  M_売上データ取込管理_付加情報.企業CD
	        	  AND M_NECIﾃﾞｰﾀ取込管理.店舗CD =  M_売上データ取込管理_付加情報.店舗CD
	        )
		END

GO


