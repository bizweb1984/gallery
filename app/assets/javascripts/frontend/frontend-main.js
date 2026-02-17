var setContentSize = function() {
  if ($('.swiper-nav').length ) {
    swiper_nav = $('.swiper-nav');
  } else {
    swiper_nav = $('.swiper-nav2');
  }

  if($(window).width() > $(window).height()) {
    container_height = $('#cboxContent').height();
    image_height = (container_height * 75 / 100);
    $('.swiper-content .artworkview_container img').css({
      height: (image_height + 'px')
    });
    $('.swiper-nav').css({
      height: (image_height + 'px')
    });
  } else {
    container_height  = parseInt($('#cboxContent').height() - swiper_nav.height());
    $('.swiper-content').css({
      height: container_height
    });
    $('.swiper-content .artworkview_container img').css({
      height: 'auto'
    });
  }
};

var minimizeThumbnail = function() {
  if ($('.swiper-nav').length ) {
    swiper_nav = $('.swiper-nav');
  } else {
    swiper_nav = $('.swiper-nav2');
  }
  hide_link = $('.minimize_swiper a');

  if (swiper_nav.hasClass('thumb_hidden')) {
    swiper_nav.removeClass('thumb_hidden');
    swiper_nav.slideToggle(400, function() {
      container_height  = parseInt($('#cboxContent').height() - swiper_nav.height());
      $('.swiper-content').css({
        height: container_height
      });
      if($(window).width() > $(window).height()) {
        image_height = (container_height * 88 / 100);
        if(container_height < (image_height + $('.swiper-caption').height())) {
          image_height = (container_height * 80 / 100);
        }
        $('.swiper-content .artworkview_container img').css({
          height: (image_height + 'px')
        });
      }
      else {
        $('.swiper-content .artworkview_container img').css({
          height: 'auto'
        });
      }
    });
    hide_link.text('HIDE THUMBNAILS');
  } else {
    swiper_nav.addClass('thumb_hidden');
    swiper_nav.slideToggle(400, function() {
      container_height  = parseInt($('#cboxContent').height());
      $('.swiper-content').css({
        height: container_height
      });
      image_height = (container_height * 80 / 100);
      $('.swiper-content .artworkview_container img').css({
        height: (image_height + 'px')
      });
    });
    hide_link.text('SHOW THUMBNAILS');
  }
};

function add_images_to_popup(ids, slideShow){
  var workIds =  ids.slice(0,6);

  $.getJSON("/home/get_work_photos?ids="+workIds, function( data ) {
    slideShow.AddImages(data);
    $("body").on('click', ".art_work_view", function(e){
      var element = $(e.target);
      var idx = element.data("slideshowindex");
      if (idx !== null){
        slideShow.Open(idx);
      }
    });

    if(ids.length>workIds.length){
      setTimeout(function(){
        add_images_to_popup(ids.slice(6,ids.length), slideShow);
      }, 1000);
    }
  });
}

function artwork_colorbox() {
  if ($("#results").length) {
    // Binding images click to open the Slideshow
    $("body").on('click', ".art_work_view", function(e){
      var images = $("#results").data("popup");
      var slideShow = new SlideShow(images);
      var element = $(e.target);
      var idx = element.data("slideshowindex");
      if (idx !== null){
          slideShow.Open(idx);
      }
    });

    // var images = $("#results").data("popup");
    // var allResultIds = $("#results").data("work-ids");
    // var totalImage = (allResultIds || images).length;
    // var slideShow = new SlideShow([], totalImage);
    // alert(totalImage);
    // add_images_to_popup(allResultIds, slideShow);
  }

  if ($("#results_exhibition").length) {
    // Binding images click to open the Slideshow
    $("body").on('click', ".art_work_installation_photos", function(e){
      var images = $("#results_exhibition").data("popup");
      var slideShow = new SlideShow(images);
      var element = $(e.target);
      var idx = element.data("slideshowindex");
      if (idx !== null){
          slideShow.Open(idx);
      }
    });
  }

  if ($("#results_raisonne").length) {
    // Binding images click to open the Slideshow
    $("body").on('click', ".raisonne_image", function(e){
      var images = $("#results_raisonne").data("popup");
      var slideShow = new SlideShow(images);
      var element = $(e.target);
      var idx = element.data("slideshowindex");
      if (idx !== null){
          slideShow.Open(idx);
      }
    });
  }
}

function selected_paintings_colorbox() {

}

function selected_drawings_colorbox() {

}

function scrapbook_colorbox() {
  $('.scrapbook_view').colorbox({
    maxWidth:'95%',
    maxHeight:'95%',
    opacity: 0.94,
    scrolling: false
  });
}

function init_map() {
  $('#world-map').vectorMap({
    backgroundColor: '#ffffff',
    zoomOnScroll: false,
    regionStyle: {
      initial: {
        fill: '#e5e5e5'
      },
      hover: {
        fill: "#bababa"
      }
    },
    markerStyle: {
      hover: {
        fill: '#b25861'
      },
      selected: {
        fill: '#b25861'
      }
    },
    showTooltip: false,
    markers: mapMarkers,
    markersSelectable: true,
    markersSelectableOne: true,
    zoomStep: 1.7,
    focusOn: {
      x: 0.3,
      y: 0.4,
      scale: 2
    },
    onMarkerOver: function(event, index){
    },
    onMarkerOut: function(event, index){
    },
    onRegionClick: function(event, code){
      $(".marker-popup").hide();
    },
    onMarkerClick: function (event, index) {
      // $(mapMarkers[index].popup_id)).css({})
      pos = $('circle[data-index='+index+']').offset();
      $(".marker-popup").hide();
      $(mapMarkers[index].popup_id).css({ top: pos.top+8, left: pos.left+5 }).show();
    },
    onRegionLabelShow: function(element, label, code) {
    }
  });
}

function open_registration_request() {
  if($("#results, #exhibition_content, #bibliography_content").length) {
    $('#registration_request').modal('show');
  }
}

var goToCatalogue = function() {
  $.cookie('register_prompt', 'true', { expires: 365 });
  window.location.replace("/home/catalogue_raisonne");
};

function rescroll(){
  $('.scrollable-data').show("slow");
    // hide everything that is out of bound
  $('.scrollable-data').filter(function(index){
    return ($(this).position().top > $(window).height()+$(window).scrollTop());
  }).hide();

}

function onScroll(event){
    rescroll();
    var scrollPos = $(document).scrollTop();
    $('.dropdown-period a').each(function () {
        var currLink = $(this);
        var refElement = $(currLink.attr("href"));
        if (refElement.position().top <= scrollPos && refElement.position().top + refElement.height() > scrollPos) {
          $('.dropdown-period').removeClass("active");
          currLink.parent().addClass("active");
        }
        else{
          currLink.parent().removeClass("active");
        }
    });
}

$(document).ready(function() {
  if ($('#main-nav').length > 0) {
    var navpos = $('#main-nav').offset();
    $(window).bind('scroll', function() {
      if ($(window).scrollTop() > navpos.top) {
        $('#main-nav').addClass('fixed');
      } else {
        $('#main-nav').removeClass('fixed');
      }
    });
  }

  if (window.location.pathname == '/home/bibliography') {
    $(window).scroll(function() {
      if ($(window).scrollTop() + $(window).height() == $(document).height()) {
        $('#load-more-content').fadeIn('slow');
      }
    });
  }

  if (window.location.pathname == '/home/chronology') {

    $(document).on("scroll", onScroll);

    //smoothscroll
    $('.dropdown-period a[href^="#"]').on('click', function(e) {
      e.preventDefault();
      $(document).off("scroll");

      $('a').each(function() {
        $(this).parent().removeClass('active');
      })
      $(this).parent().addClass('active');

      var target = this.hash,
        menu = target;

      $target = $(target);

      $target.prev().find('.scrollable-data').show();
      $(target + " .scrollable-data").show();

      var scrollTo = $target.offset().top - 140;
      $('html, body').stop().animate({
        'scrollTop': scrollTo
      }, 500, 'swing', function() {
        $(document).on("scroll", onScroll);
      });
    });
  }

  rescroll();

  $(".custom-scroll").mCustomScrollbar({
    axis: "y",
    theme: "light-3",
    scrollInertia: 400,
    advanced: { autoExpandHorizontalScroll: true }
  });
  $("#timeline-scroll").mCustomScrollbar({
    axis: "x",
    theme: "light-3",
    scrollInertia: 400,
    advanced: { autoExpandHorizontalScroll: true }
  });
  init_map();

  function buildFilmRoll() {
      if ($('#film_roll').length) {
          fr = new FilmRoll({
              container: '#film_roll',
              pager: false,
              no_css: true
          });
          fr.resize();
          fr.moveRight();
          fr.moveLeft();
          fr.configureWidths();
          fr.configureSwipe();
          fr.configureScroll();
          fr.configureLoad();
          fr.configureHover();
          fr.clearScroll();
          $('#film_roll').on('film_roll:moved', function(event) {
              $('.slideshow-recordset').html('Image ' +(fr.index+1)+' of '+fr.children.length);
          });
      }
  }
    buildFilmRoll();
    $(".select_work_type").click(function(e) {
        e.preventDefault();
        url = $(e.currentTarget).data("src");
        type = $(e.currentTarget).data("type");
        $.get(url, {type: type}).success(function(resp) {
            parentFilmRoll = $("#film_roll").parent('.session');
            $("#film_roll").remove();
            parentFilmRoll.prepend("<div id='film_roll'></div>");
            $("#film_roll").html(resp);
            buildFilmRoll();
            if( type == "drawings")
                $(".title.selected").html("A Drawings View");
            else if(type == "lithographs")
                $(".title.selected").html("A Lithographs View");
            else if(type == "paintings")
                $(".title.selected").html("A Paintings View");
            else
                $(".title.selected").html("A Murals View");
        });
    });
  $('#exhibition_cover img').imagesLoaded( function() {
    cover_height = $('#exhibition_cover').height();

    $('#exhibitions_center').dotdotdot({
      after: "a.readmore",
      height: cover_height
    });

    var isTruncated = $("#exhibitions_center").triggerHandler("isTruncated");
    if (isTruncated) {
      $("#exhibitions_center a.readmore").show();
    }

    $("#exhibitions_center a.readmore").click(function() {
      var self = $("#exhibitions_center");
      var originalContent = self.triggerHandler("originalContent");
      self.html('').append(originalContent).find('a.more').remove();
    });
  });

  // $('#collapse-one').dotdotdot({
  //   after: "a.readmore",
  //   height: cover_height,
  // });

  artwork_colorbox();
  selected_paintings_colorbox();
  selected_drawings_colorbox();
  scrapbook_colorbox();

  $(document).on('click', '.zoom_view', function() {
    img = $(this).siblings('img');
    if ($(this).hasClass('zoomed')) {
      $(this).removeClass('zoomed');
      $(this).css('right', '10px');
      $(this).html('<i class="fa fa-lg fa-search-plus"></i>');
      img.removeData('elevateZoom');
      $('.zoomWrapper img.zoomed').unwrap();
      $('.zoomContainer').remove();
      return false;
    } else {
      $(this).addClass('zoomed');
      $(this).html('<i class="fa fa-lg fa-search-minus"></i>');
      $(this).css('right', '-25px');
      img.elevateZoom({
        zoomType  : "lens",
        lensShape : "rectangle",
        containLensZoom: true,
        lensBorderSize: 0,
        borderSize: 0,
        lensSize : 200
      });
      return false;
    }
  });

  if ($('.carousel-inner').length) {
    $(".carousel-inner").swipe({
      swipeLeft: function() {
        $('a.carousel-slider-right-button').click();
      },
      swipeRight: function() {
        $('a.carousel-slider-left-button').click();
      }
    });
  }

  $('#limit').change(function(event) {
    $('#limit_form').submit();
  });

  $('li.active', '.dropdown-toggle').parents('li').toggleClass('open');

  $("a.dropdown-toggle").click(function(){
    if($(this).hasClass("open")){
      $(this).removeClass("open");
    }else{
      $(this).addClass("open");
    }
  });

  $('.size_tooltip').tooltip();

  if ($(window).width() < 640) {
    $.cookie('guston_small', 'true', { expires: 365 });
  } else {
    $.cookie('guston_small', 'false', { expires: 365 });
  }

  $("#exhibition_form select").change(function() {
    $(this).closest('form').trigger('submit');
  });

  $(document).on('click', ".hide_thumbnails", function() {
    minimizeThumbnail();
    return false;
  });

  $("#raisonne_exhibition_form").submit(function() {
    if ($("#raisonne_exhibition_year_begin").val() !== "") {
      if ($("#raisonne_exhibition_year_end").val() !== "") {
        $('#raisonne_exhibition_year').val(
          $("#raisonne_exhibition_year_begin").val() + "-" + $("#raisonne_exhibition_year_end").val()
        );
      } else {
        $('#raisonne_exhibition_year').val(
          $("#raisonne_exhibition_year_begin").val()
        );
      }
    } else {
      $('#raisonne_exhibition_year').attr("disabled", "disabled");
    }
    $("#raisonne_exhibition_year_begin").attr("disabled", "disabled");
    $("#raisonne_exhibition_year_end").attr("disabled", "disabled");
  });

  $("#raisonne_bibliography_form").submit(function() {
    if ($("#raisonne_bibliography_year_begin").val() !== "") {
      if ($("#raisonne_bibliography_year_end").val() !== "") {
        $('#raisonne_bibliography_year').val(
          $("#raisonne_bibliography_year_begin").val() + "-" + $("#raisonne_bibliography_year_end").val()
        );
      } else {
        $('#raisonne_bibliography_year').val(
          $("#raisonne_bibliography_year_begin").val()
        );
      }
    } else {
      $('#raisonne_bibliography_year').attr("disabled", "disabled");
    }
    $("#raisonne_bibliography_year_begin").attr("disabled", "disabled");
    $("#raisonne_bibliography_year_end").attr("disabled", "disabled");
  });

  $('img', '#bibliography_content').addClass('dontend');
  $('#bibliography_content').columnize({
    columns: 2,
    lastNeverTallest: true
  });
  $('#exhibition_content').columnize({ columns: 2 });


  if($('.gridster').length > 0) {
    var gridster = $(".gridster ul").gridster({
        widget_base_dimensions: ['auto', 120],
        min_cols: 1,
        max_cols: 6,
        widget_margins: [5, 5]
    }).data('gridster').disable();

    $('.gridster  ul').css({'width': $(window).width()});

  }

  $(document).bind('cbox_open', function() {
    $('body').css({ overflow: 'hidden' });
  }).bind('cbox_closed', function() {
    $('body').css({ overflow: '' });
  });

  if($("#registration_request").length) {
    setTimeout(open_registration_request, 1000);
  }
  if ($('.alert').text().length > 0) {
    $.cookie('register_prompt', 'false', { expires: 365 });
    $('.alert').fadeIn('fast').delay(5000).fadeOut('slow');
  }

  var md = new MobileDetect(window.navigator.userAgent);
  if(md.phone()) {
    $(".accordion-heading", "#accordion-cat-raisonne").attr("data-toggle", "collapse");
    $("#heading-one", "#accordion-cat-raisonne").attr("href", "#collapse-one");
    $("#heading-two", "#accordion-cat-raisonne").attr("href", "#collapse-two");
    $("#heading-three", "#accordion-cat-raisonne").attr("href", "#collapse-three");
    $(".accordion-body", "#accordion-cat-raisonne").addClass("collapse");
    $(".accordion-heading h5.title").addClass("panel-title accordion-toggle");
    $(".accordion-heading").addClass("collapsed");
    $("#collapse-two, #collapse-three").parents(".side_shadow").css("min-height", "initial");
    $("#content").css("padding-top", "30px");
    $(".flash_notification").css("padding-top", "55px");
  }

  $('#works_images').jcarousel({
    visible: 3,
    scroll: 1
  });

  $('#works_images2').jcarousel({
    visible: 4,
    scroll: 1
  });

  $(".raisonne_thumb").click(function() {
    $(".raisonne_image").attr('src', $(this).attr('href'));
    $(".raisonne_image").data("slideshowindex", $(this).data("idx"));
    return false;
  });

  $("#main-nav .control-period").bind( "click",function(){
    $("#main-nav ol").toggleClass('nav-collapse', 500);

    if ($("#main-nav .control-period .fa-chevron-right").length>0){
      $("#main-nav .control-period .fa").removeClass("fa-chevron-right").addClass("fa-chevron-left");
    }else{
      $("#main-nav .control-period .fa").removeClass("fa-chevron-left").addClass("fa-chevron-right");
    }
    return false;
  });

  $(".inline").colorbox({
    inline:true, width:"95%"
  });
});
