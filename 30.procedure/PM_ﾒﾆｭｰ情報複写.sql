SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PM_ﾒﾆｭｰ情報複写
GO

CREATE  PROCEDURE PM_ﾒﾆｭｰ情報複写
	 @intKigyoCd 	int				/* 企業CD */
	,@intTani 		int				/* 複写単位（1:店舗 2:業態） */
	,@intMotoCd    	int				/* 複写元CD */
	,@vcrSakiCd 	varchar(5000)	/* 複写先CD 店舗CD(4)・区切り文字(1)で1業態1000店舗まで可能 */
	,@vcrPtn 		varchar(2)		/* 複写ﾊﾟﾀｰﾝ（'00':現→現 '01':現→新 '11':新→新 '10':新→現） */
	,@vcrUserID 	varchar(8)		/* ﾕｰｻﾞＩＤ */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_ﾒﾆｭｰ情報複写
//  版数		: 002
//  機能概要	: ﾒﾆｭｰ情報の複写処理を行う
//  引数		: @intKigyoCd 	int				企業CD 
//				: @intTani 		int				複写単位（1:店舗 2:業態） 
//				: @intMotoCd    int				複写元CD 
//				: @vcrSakiCd 	int				複写先CD 
//				: @vcrPtn 		varchar(2)		複写ﾊﾟﾀｰﾝ（1:現→現 2:現→新 3:新→新 4:新→現） 
//				: @vcrUserID 	varchar(8)		ユーザーＩＤ 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/08/06	 Rev 1.0.0 by 中本
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @vcrSQL    			varchar(8000)
DECLARE @vcrSQL_Sel			varchar(8000)
DECLARE @vcrTblNm_Moto    	varchar(4)
DECLARE @vcrTblNm_Saki    	varchar(4)
DECLARE @vcrTblNm    		varchar(2000)
DECLARE @vcrSQL_Where   	varchar(2000)
DECLARE @intIdx				int
DECLARE @vcrUpdate 			varchar(19)
DECLARE @intWkCd			int
DECLARE @vcrYoyakuDate    	varchar(10)
DECLARE @intWkTenpoCd    	int

/* システム日付の設定 */
SET @vcrUpdate = REPLACE(CONVERT(varchar(19),GETDATE(),120),'-','/')

IF @vcrPtn = '00' OR @vcrPtn = '10'
	SET @vcrTblNm_Saki = ''
ELSE
	SET @vcrTblNm_Saki = '予約'

IF @vcrPtn = '00' OR @vcrPtn = '01'
	SET @vcrTblNm_Moto = ''
ELSE
	SET @vcrTblNm_Moto = '予約'


IF @intTani = 1
	SET @vcrSQL_Where = ' AND 店舗CD=' + @vcrSakiCd
ELSE
BEGIN
	SET @vcrSQL_Where = ' AND 店舗CD IN (' + @vcrSakiCd + ')' 
	IF @vcrPtn = '00' OR @vcrPtn = '11'
		SET @vcrSQL_Where = @vcrSQL_Where + ' AND 店舗CD<>' + CONVERT(varchar,@intMotoCd)
END

/* 複写元存在ﾁｪｯｸ */
SET @intIdx = 1
WHILE @intIdx < 4
BEGIN
	IF @intIdx = 1	/* ﾒﾆｭｰｸﾞﾙｰﾌﾟ */
	BEGIN
		SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ'
	END
	ELSE  
		IF @intIdx = 2 /* ﾒﾆｭｰ部門 */
		BEGIN
			SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰ部門'
		END
		ELSE
		BEGIN /* ﾒﾆｭｰ */
			SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰ'
		END

	/* 存在ﾁｪｯｸ */
	SET @vcrSQL = 'DECLARE csrMENU CURSOR FOR' + 
				  ' SELECT 店舗CD FROM ' + @vcrTblNm + @vcrTblNm_Moto + 
				  ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) + 
				  ' AND 店舗CD=' + CONVERT(varchar,@intMotoCd)	

	EXECUTE(@vcrSQL) 
    IF @@error <> 0
        RETURN @@error

	/* カーソルのオープン */
	OPEN csrMENU	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrMENU 
	      INTO @intWkCd

	/* 複写元データが存在しない場合エラー */
	IF @@FETCH_STATUS = -1 
	BEGIN
		/* カーソルを閉じる */
		Close csrMENU
		/* カーソルを削除 */
		DEALLOCATE csrMENU	
		RETURN @intIdx
	END	

	/* カーソルを閉じる */
	Close csrMENU
	/* カーソルを削除 */
	DEALLOCATE csrMENU	

	SET @intIdx = @intIdx + 1
END

SET @intIdx = 1
WHILE @intIdx < 4
BEGIN
	IF @intIdx = 1	/* ﾒﾆｭｰｸﾞﾙｰﾌﾟ */
	BEGIN
		SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ'
		SET @vcrSQL_Sel = 'M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ' + @vcrTblNm_Moto + '.企業CD' + 
						  ',M_店舗.業態CD' 
		IF @intTani = 1
			SET @vcrSQL_Sel = @vcrSQL_Sel + ',' + @vcrSakiCd 
		ELSE
			SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_店舗.店舗CD' 
 
		SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ' + @vcrTblNm_Moto + '.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD' + 
						  ',M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ' + @vcrTblNm_Moto + '.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称' + 
						  ',M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ' + @vcrTblNm_Moto + '.売上形態' + 
						  ',' + '''' + @vcrUserID + '''' + 
						  ',' + '''' + @vcrUpdate + ''''
	END
	ELSE  
		IF @intIdx = 2 /* ﾒﾆｭｰ部門 */
		BEGIN
			SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰ部門'
			SET @vcrSQL_Sel = 'M_ｻﾝ店舗ﾒﾆｭｰ部門' + @vcrTblNm_Moto + '.企業CD' + 
							  ',M_店舗.業態CD' 
			IF @intTani = 1
				SET @vcrSQL_Sel = @vcrSQL_Sel + ',' + @vcrSakiCd 
			ELSE
				SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_店舗.店舗CD' 

		    SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_ｻﾝ店舗ﾒﾆｭｰ部門' + @vcrTblNm_Moto + '.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ部門' + @vcrTblNm_Moto + '.ﾒﾆｭｰ部門CD' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ部門' + @vcrTblNm_Moto + '.ﾒﾆｭｰ部門名称' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ部門' + @vcrTblNm_Moto + '.DM売上対象区分' + 
							  ',' + '''' + @vcrUserID + '''' + 
							  ',' + '''' + @vcrUpdate + ''''
		END
		ELSE
		BEGIN /* ﾒﾆｭｰ */
			SET @vcrTblNm = 'M_ｻﾝ店舗ﾒﾆｭｰ'
			SET @vcrSQL_Sel = 'M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.企業CD' + 
							  ',M_店舗.業態CD'  
			IF @intTani = 1
				SET @vcrSQL_Sel = @vcrSQL_Sel + ',' + @vcrSakiCd 
			ELSE
				SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_店舗.店舗CD' 

			SET @vcrSQL_Sel = @vcrSQL_Sel + ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾒﾆｭｰ部門CD' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾒﾆｭｰCD' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾒﾆｭｰCDX' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾒﾆｭｰ名称' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.売価' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.原価' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.原価率' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.内容量' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾁｹｯﾄ区分' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ﾁｹｯﾄﾒﾆｭｰCD' + 
							  ',M_ｻﾝ店舗ﾒﾆｭｰ' + @vcrTblNm_Moto + '.ｶｳﾝﾀ' + 
							  ',' + '''' + @vcrUserID + '''' + 
							  ',' + '''' + @vcrUpdate + ''''
		END

	/* 存在ﾁｪｯｸ */
	SET @vcrSQL = 'DECLARE csrMENU CURSOR FOR' + 
				  ' SELECT 店舗CD FROM ' + @vcrTblNm + @vcrTblNm_Saki + 
			      ' WHERE' + 	
				  ' 企業CD=' + CONVERT(varchar,@intKigyoCd) + 
				  @vcrSQL_Where	
	EXECUTE(@vcrSQL) 
    IF @@error <> 0
        RETURN @@error

	/* カーソルのオープン */
	OPEN csrMENU	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrMENU 
	      INTO @intWkCd

	/* 複写元データが存在する場合 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* INSERT先初期化 */
		SET @vcrSQL = 'DELETE FROM ' + @vcrTblNm + @vcrTblNm_Saki +
					  ' WHERE' + 	
					  ' 企業CD=' + CONVERT(varchar,@intKigyoCd) + 
					  @vcrSQL_Where	
						
		EXECUTE(@vcrSQL) 
	    IF @@error <> 0
	        RETURN @@error
	END	

	/* カーソルを閉じる */
	Close csrMENU
	/* カーソルを削除 */
	DEALLOCATE csrMENU

	/**************/
	/*  複写処理  */
	/**************/
	SET @vcrSQL = 'INSERT INTO ' + @vcrTblNm + @vcrTblNm_Saki +
				  ' SELECT ' + @vcrSQL_Sel + 
				  ' FROM (SELECT * FROM ' + @vcrTblNm + @vcrTblNm_Moto +  
				  ' WHERE ' + @vcrTblNm + @vcrTblNm_Moto + '.企業CD=' + CONVERT(varchar,@intKigyoCd) +   
				  ' AND ' + @vcrTblNm + @vcrTblNm_Moto + '.店舗CD=' + CONVERT(varchar,@intMotoCd) + 
				  ' ) AS ' + @vcrTblNm + @vcrTblNm_Moto	
	IF @intTani = 1
		SET @vcrSQL = @vcrSQL + ',(SELECT 企業CD,業態CD,店舗CD FROM M_店舗 WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) +
					  ' AND 店舗CD=' + @vcrSakiCd + ') AS M_店舗'
  	ELSE
	BEGIN
		SET @vcrSQL = @vcrSQL + ',(SELECT 企業CD,業態CD,店舗CD FROM M_店舗 WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) +
					  ' AND 店舗CD IN (' + @vcrSakiCd + ')'   
		IF @vcrPtn = '00' OR @vcrPtn = '11'
			SET @vcrSQL = @vcrSQL + ' AND 店舗CD<>' + CONVERT(varchar,@intMotoCd)   
		SET @vcrSQL = @vcrSQL + ') AS M_店舗'
	END

	EXECUTE(@vcrSQL) 

    IF @@error <> 0
        RETURN @@error

	/****************************************/
	/*  新→現のとき、複写元ﾃﾞｰﾀ（新）をｸﾘｱ */
	/****************************************/
	IF @vcrPtn = '10' 
	BEGIN
		SET @vcrSQL = 'DELETE FROM ' + @vcrTblNm + @vcrTblNm_Moto +  
				      ' WHERE ' + @vcrTblNm + @vcrTblNm_Moto + '.企業CD=' + CONVERT(varchar,@intKigyoCd) +   
				      ' AND ' + @vcrTblNm + @vcrTblNm_Moto + '.店舗CD=' + CONVERT(varchar,@intMotoCd)
		EXECUTE(@vcrSQL) 
	    IF @@error <> 0
	        RETURN @@error
	END
	SET @intIdx = @intIdx + 1
END

/****************************************/
/*  新→現のとき、新ﾃﾞｰﾀ情報をｸﾘｱ       */
/****************************************/
IF @vcrPtn = '10' 
BEGIN
	UPDATE 
		M_ｻﾝﾒﾆｭｰ管理
	SET 
		予約日=''
	WHERE
		企業CD=@intKigyoCd
		AND 店舗CD=@intMotoCd

	IF @@error <> 0
        RETURN @@error
END

/****************************************/
/*  M_ｻﾝ複写履歴に登録                  */
/****************************************/
SET @vcrSQL = 'INSERT INTO M_ｻﾝ複写履歴 (' + 
              '企業CD,複写日時,複写元店舗CD,複写先店舗CD,複写元ﾒﾆｭｰ,複写先ﾒﾆｭｰ)' + 
			  ' SELECT 企業CD,' + '''' + @vcrUpdate + '''' + 
			  ',' + CONVERT(varchar,@intMotoCd) + ',店舗CD' + 
			  ',' + SUBSTRING(@vcrPtn,1,1) + ',' + SUBSTRING(@vcrPtn,2,1) + 
 			  ' FROM M_店舗 ' + 
              ' WHERE 企業CD=' + CONVERT(varchar,@intKigyoCd) +
			  '	AND 店舗CD IN (' + @vcrSakiCd + ')'

EXECUTE(@vcrSQL) 
IF @@error <> 0
	RETURN @@error

/* 正常終了 */
RETURN 0

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
