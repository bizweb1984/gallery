class Admin::ContentTextsController < AdminController
  load_and_authorize_resource

  def index
    @content_texts = ContentText.all
  end

  def update_texts
    @content_texts = ContentText.update(params[:content_texts].keys, params[:content_texts].values).reject { |p| p.errors.empty? }

    if @content_texts.empty?
      flash[:notice] = "Texts was successfully updated."
      redirect_to admin_content_texts_path
    else
      render :action => "index"
    end
  end

  private
  def content_text_params
    params.require(:content_text).permit(:title, :content, :page_type)
  end

end
