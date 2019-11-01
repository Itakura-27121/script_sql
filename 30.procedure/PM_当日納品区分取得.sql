SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PM_当日納品区分取得
GO

CREATE  PROCEDURE PM_当日納品区分取得
	 @intShiiresakiCd 	int				/* 仕入先CD */
	,@numKigyoCd	 	numeric(8,0)	/* 企業CD */
	,@numTenpoCd	 	numeric(4,0)	/* 店舗CD */
	,@numEigyoshoCd	 	numeric(4,0)	/* 営業所CD */
	,@strHacchubi	 	varchar(10)		/* 発注日CD */
	,@intHaisoPattern	int				/* 配送パターンCD */


AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_当日納品区分取得
//  版数		: 002
//  機能概要	: 当日納品が可能かどうか判断する
//  引数		: @intShiiresakiCd 	仕入先CD
//				: @numKigyoCd	 	企業CD
//				: @numTenpoCd	 	店舗CD
//				: @numEigyoshoCd	営業所CD
//				: @strHacchubi	 	発注日CD
//              : @intHaisoPattern	配送パターンCD
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/06/10	 Rev 1.0.0 by 中本
//              : 2005/07/21     Rev 5.7.15 by 安倍 配送パターン追加対応
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @numChkCd 	numeric(8,0)	/* 存在チェック用CD */
DECLARE @numIdx 	int				/* ループカウンタ */

DECLARE @vcrNm 		varchar(10)
DECLARE @vcrCd 		varchar(4)
DECLARE	@vcrSQL 	varchar(2000)

	/* 店舗<>0か？*/
	if @numKigyoCd <> 0 
	BEGIN
		if @numTenpoCd <> 0
		BEGIN
			/* 店舗検索----------------------------------------------------------------------- */
			SET @numChkCd = NULL

			/* 全配送以外の場合 */
			IF @intHaisoPattern <> 99999
			BEGIN
				SELECT @numChkCd = 仕入先CD 
				FROM M_仕入先ｶﾚﾝﾀﾞ
				WHERE 企業CD=@numKigyoCd
					AND 仕入先CD=@intShiiresakiCd 
					AND 店舗CD=@numTenpoCd	 
					AND 営業所CD=@numEigyoshoCd
					AND 発注日=@strHacchubi
					AND 発注日=納品日
					AND 配送パターンCD=@intHaisoPattern
			END
			/* 全配送の場合 */
			ELSE
			BEGIN
				SELECT @numChkCd = 仕入先CD 
				FROM M_仕入先ｶﾚﾝﾀﾞ
				WHERE 企業CD=@numKigyoCd
					AND 仕入先CD=@intShiiresakiCd 
					AND 店舗CD=@numTenpoCd	 
					AND 営業所CD=@numEigyoshoCd
					AND 発注日=@strHacchubi
					AND 発注日=納品日
			END

			IF @numChkCd IS NOT NULL 
			BEGIN
				RETURN 1
			END

			/* 営業所取得----------------------------------------------------------------------- */
			SET @numChkCd = NULL
			SELECT @numChkCd = 営業所CD
			FROM M_仕入先営業所設定
			WHERE 
				企業CD=@numKigyoCd
				AND 仕入先CD=@intShiiresakiCd 
				AND 店舗CD=@numTenpoCd	 

			IF @numChkCd IS NULL 
			BEGIN
				SET @numEigyoshoCd = 0
			END
			ELSE
			BEGIN
				SET @numEigyoshoCd = @numChkCd
			END
		END
	END
	ELSE
	BEGIN
		/* 営業所検索----------------------------------------------------------------------- */
		SET @numChkCd = NULL
	
		/* 全配送以外の場合 */
		IF @intHaisoPattern <> 99999
		BEGIN
			SELECT @numChkCd = 仕入先CD 
			FROM M_仕入先ｶﾚﾝﾀﾞ
			WHERE 企業CD=@numKigyoCd
				AND 仕入先CD= @intShiiresakiCd 
				AND 店舗CD=0
				AND 営業所CD= @numEigyoshoCd 
				AND 発注日= @strHacchubi 
				AND 発注日=納品日
				AND 配送パターンCD=@intHaisoPattern
		END
		/* 全配送の場合 */
		ELSE
		BEGIN
			SELECT @numChkCd = 仕入先CD 
			FROM M_仕入先ｶﾚﾝﾀﾞ
			WHERE 企業CD=@numKigyoCd
				AND 仕入先CD= @intShiiresakiCd 
				AND 店舗CD=0
				AND 営業所CD= @numEigyoshoCd 
				AND 発注日= @strHacchubi 
				AND 発注日=納品日
		END
	
		IF @numChkCd IS NOT NULL 
			RETURN 1
	END

	/* 営業所検索----------------------------------------------------------------------- */
	SET @numChkCd = NULL

	/* 全配送以外の場合 */
	IF @intHaisoPattern <> 99999
	BEGIN
		SELECT @numChkCd = 仕入先CD 
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD=0
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD= @numEigyoshoCd 
			AND 発注日= @strHacchubi 
			AND 発注日=納品日
			AND 配送パターンCD=@intHaisoPattern
	END
	/* 全配送の場合 */
	ELSE
	BEGIN
		SELECT @numChkCd = 仕入先CD 
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD=0
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD= @numEigyoshoCd 
			AND 発注日= @strHacchubi 
			AND 発注日=納品日
	END

	IF @numChkCd IS NOT NULL 
		RETURN 1

	/* 企業検索----------------------------------------------------------------------- */
	SET @numChkCd = NULL

	/* 全配送以外の場合 */
	IF @intHaisoPattern <> 99999
	BEGIN
		SELECT @numChkCd = 仕入先CD
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD= @numKigyoCd 
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD= 0 
			AND 発注日=@strHacchubi 
			AND 発注日=納品日
			AND 配送パターンCD=@intHaisoPattern
	END
	/* 全配送の場合 */
	ELSE
	BEGIN
		SELECT @numChkCd = 仕入先CD
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD= @numKigyoCd 
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD= 0 
			AND 発注日=@strHacchubi 
			AND 発注日=納品日
	END

	IF @numChkCd IS NOT NULL 
		RETURN 1

	/* 全営業所検索----------------------------------------------------------------------- */
	SET @numChkCd = NULL

	/* 全配送以外の場合 */
	IF @intHaisoPattern <> 99999
	BEGIN
		SELECT @numChkCd = 仕入先CD 
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD=0
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD=0
			AND 発注日= @strHacchubi 
			AND 発注日= 納品日
			AND 配送パターンCD=@intHaisoPattern
	END
	/* 全配送の場合 */
	ELSE
	BEGIN
		SELECT @numChkCd = 仕入先CD 
		FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 企業CD=0
			AND 仕入先CD= @intShiiresakiCd 
			AND 店舗CD=0
			AND 営業所CD=0
			AND 発注日= @strHacchubi 
			AND 発注日= 納品日
	END

	IF @numChkCd IS NOT NULL 
		RETURN 1

	/* 店舗または地区の場合 */
	IF @numTenpoCd <> 0 or @numEigyoshoCd <> 0 
	BEGIN
		IF @numTenpoCd <> 0 
		BEGIN
			SET @vcrNm = '店舗'
			SET @vcrCd = @numTenpoCd	
		END
		ELSE
		BEGIN
			SET @vcrNm = '地区'
			SET @vcrCd = @numEigyoshoCd	
		END

		SET @numChkCd = NULL
		SET @vcrSQL = 'DECLARE csrNohinKbn CURSOR FOR ' + 
						'SELECT ' + 
				   	  	'納品日' + CONVERT(varchar,DATEPART(weekday,(@strHacchubi))) +
				   	   	' FROM M_配送基本' + @vcrNm +
				   		' WHERE 企業CD=' + CONVERT(varchar,@numKigyoCd) +
				   		' AND 仕入先CD=' + CONVERT(varchar,@intShiiresakiCd) +
				   		' AND ' + @vcrNm + 'CD=' + @vcrCd +
				   		' AND 当日納品区分=1' 	
		/* 全配送以外の場合ならば */
		IF @intHaisoPattern <> 99999
		BEGIN
			SET @vcrSQL = @vcrSQL + ' AND 配送パターンCD = ' + CONVERT(varchar,@intHaisoPattern)
		END

		EXECUTE(@vcrSQL)

		OPEN csrNohinKbn
		FETCH NEXT FROM csrNohinKbn INTO @numChkCd
		
		/* 取得した配送日に当日配送が設定されているならば */
		IF @numChkCd <> 0 And @numChkCd IS NOT NULL
		BEGIN
			Close csrNohinKbn
			DEALLOCATE csrNohinKbn
		 	RETURN 1
		END
		Close csrNohinKbn
		DEALLOCATE csrNohinKbn
	END

	/* 店舗で当日納品が設定されていない場合、M_基本配送地区を検索 */
	IF @numTenpoCd <> 0
	BEGIN
		SET @numChkCd = NULL
		SET @vcrSQL = 'DECLARE csrNohinKbn CURSOR FOR ' + 
						'SELECT ' + 
				  	 	'納品日' + CONVERT(varchar,DATEPART(weekday,(@strHacchubi))) +
				   		' FROM M_配送基本地区' + 
				   		' WHERE 企業CD=' + CONVERT(varchar,@numKigyoCd) +
				   		' AND 仕入先CD=' + CONVERT(varchar,@intShiiresakiCd) +
				   		' AND 地区CD=' + CONVERT(varchar,@numEigyoshoCd) +
				   		' AND 当日納品区分=1' 	
		/* 全配送以外の場合ならば */
		IF @intHaisoPattern <> 99999
		BEGIN
			SET @vcrSQL = @vcrSQL + ' AND 配送パターンCD = ' + CONVERT(varchar,@intHaisoPattern)
		END

		EXECUTE(@vcrSQL)

		OPEN csrNohinKbn
		FETCH NEXT FROM csrNohinKbn INTO @numChkCd
		
		/* 取得した配送日に当日配送が設定されているならば */
		IF @numChkCd <> 0 And @numChkCd IS NOT NULL
		BEGIN
			Close csrNohinKbn
			DEALLOCATE csrNohinKbn
		 	RETURN 1
		END
		Close csrNohinKbn
		DEALLOCATE csrNohinKbn
	END	

	/* 企業の場合、または店舗、地区で当日納品が設定されていない場合 */
	SET @numChkCd = NULL
	SET @vcrSQL = 'DECLARE csrNohinKbn CURSOR FOR ' + 
				   'SELECT ' + 
	   			   '納品日' + CONVERT(varchar,DATEPART(weekday,(@strHacchubi))) +
				   ' FROM M_配送基本' + 
				   ' WHERE 企業CD=' + CONVERT(varchar,@numKigyoCd) +
				   ' AND 仕入先CD=' + CONVERT(varchar,@intShiiresakiCd) +
				   ' AND 当日納品区分=1' 	
	/* 全配送以外の場合ならば */
	IF @intHaisoPattern <> 99999
	BEGIN
		SET @vcrSQL = @vcrSQL + ' AND 配送パターンCD = ' + CONVERT(varchar,@intHaisoPattern)
	END
			   
	EXECUTE(@vcrSQL)

	OPEN csrNohinKbn
	FETCH NEXT FROM csrNohinKbn INTO @numChkCd
	
	/* 取得した配送日に当日配送が設定されているならば */
	IF @numChkCd <> 0 And @numChkCd IS NOT NULL
	BEGIN
		Close csrNohinKbn
		DEALLOCATE csrNohinKbn
	 	RETURN 1
	END
	Close csrNohinKbn
	DEALLOCATE csrNohinKbn


/* 全て存在しなかった場合は、当日締時間変更不可 */
RETURN 0
