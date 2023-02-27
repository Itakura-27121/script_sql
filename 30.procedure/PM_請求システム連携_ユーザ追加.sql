if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_請求システム連携_ユーザ追加]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_請求システム連携_ユーザ追加]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_請求システム連携_ユーザ追加
	  @varUserID       varchar(8)      /* ﾕｰｻﾞID */
	, @numKaisou1Cd    numeric(8,0)    /* 階層1CD */
	, @varKaisou1Name  varchar(50)     /* 階層1名称 */
	, @numKaisou2Cd    numeric(8,0)    /* 階層2CD */
	, @varKaisou2Name  varchar(50)     /* 階層2名称 */
	, @varUserName     nvarchar(255)   /* ﾕｰｻﾞ名 */
	, @chaPassword     char(8)         /* ﾊﾟｽﾜｰﾄﾞ */
	, @varMailAddress  varchar(50)     /* ﾒｰﾙｱﾄﾞﾚｽ */
	, @numMenuNumber   numeric(18,0)   /* ﾒﾆｭｰ番号 */
	, @varUpdateUserID varchar(8)	   /* 更新ﾕｰｻﾞID */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PM_請求システム連携_ユーザ追加
 * 機能概要     : 請求システムで請求のみ利用ユーザ追加時に、このプロシージャをCALLし通常DBの必要テーブルを登録する。
 * 引数         : @varUserID       : 登録ﾕｰｻﾞID
 *              : @numKaisou1Cd    : 登録階層1CD
 *              : @varKaisou1Name  : 登録階層1名称
 *              : @numKaisou2Cd    : 登録階層2CD
 *              : @varKaisou2Name  : 登録階層2名称
 *              : @varUserName     : 登録ﾕｰｻﾞ名
 *              : @chaPassword     : 登録ﾊﾟｽﾜｰﾄﾞ
 *              : @varMailAddress  : 登録ﾒｰﾙｱﾄﾞﾚｽ
 *              : @numMenuNumber   : 登録ﾕｰｻﾞが利用するﾒﾆｭｰ番号
 *              : @varUpdateUserID : 登録処理を行ったﾕｰｻﾞID
 * 備考         : 
 * 更新履歴     : Rev 23.2.27  V2A9-458 請求システムID発行・紐付け機能の開発（s-1203） by 鈴木
 ************************************************************************/
	
	MERGE M_ユーザ
	USING (SELECT @varUserID AS ﾕｰｻﾞID
	            , @numKaisou1Cd AS 階層1CD
	            , @numKaisou2Cd AS 階層2CD
	      ) TMP
	   ON TMP.ﾕｰｻﾞID = M_ユーザ.ﾕｰｻﾞID
	  AND TMP.階層1CD = M_ユーザ.企業CD
	  AND TMP.階層2CD = M_ユーザ.店舗CD
	WHEN MATCHED THEN UPDATE
	  SET 企業名称 = @varKaisou1Name
	    , 店舗名称 = @varKaisou2Name
	    , ﾕｰｻﾞ名   = @varUserName
	    , ﾊﾟｽﾜｰﾄﾞ  = @chaPassword
	    , 更新日付 = replace(CONVERT([varchar],getdate(),(120)),'-','/')
	WHEN NOT MATCHED BY TARGET THEN INSERT
	    ( ﾕｰｻﾞID
	    , 企業CD, 企業名称
	    , 店舗CD, 店舗名称
	    , ﾕｰｻﾞ名
	    , ﾊﾟｽﾜｰﾄﾞ
	    , 利用者区分
	    , ﾒｰﾙｱﾄﾞﾚｽ
	    , ﾏｲﾒﾆｭｰ使用区分, ﾛｸﾞｲﾝ履歴使用区分, Email公開, お客様情報更新
	    , 更新日付
	    ) VALUES
	    ( @varUserID
	    , @numKaisou1Cd, @varKaisou1Name
	    , @numKaisou2Cd, @varKaisou2Name
	    , @varUserName
	    , @chaPassword
	    , 7 --請求のみ利用
	    , @varMailAddress
	    , 1, 1, 1, 1
	    , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	    )
	;
	
	
	INSERT INTO M_メニュー管理
	     ( 企業CD
	     , ﾕｰｻﾞID
	     , ﾒﾆｭｰ番号
	     , 更新ﾕｰｻﾞID
	     , 更新日付
	     ) 
	SELECT @numKaisou1Cd
	     , @varUserID
	     , @numMenuNumber
	     , @varUpdateUserID
	     , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	 WHERE NOT EXISTS
	       (SELECT *
	          FROM M_メニュー管理
	         WHERE 企業CD = @numKaisou1Cd
	           AND ﾕｰｻﾞID = @varUserID
	           AND ﾒﾆｭｰ番号 = @numMenuNumber
	       )
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
