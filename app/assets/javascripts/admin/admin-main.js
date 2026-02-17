function setup_datepicker() {
  $(".cds").datepicker({
    format: 'mm-dd-yyyy'
  });

  $('.input-daterange').datepicker({
    format: 'mm-dd-yyyy',
    autoclose: true
  });
}

function setup_timepicker() {
  $(".timepicker").timepicker({
    minuteStep: 1,
    defaultTime: false
  });
}

function show_loader() {
  $('#loading_container').fadeIn('fast');
}


function search_work() {
  $.get($("#search_work_form").attr("action"), $("#search_work_form").serialize(), null, "script");
  return false;
}

function search_archival_photo() {
  $.get($("#search_archival_photo_form").attr("action"), $("#search_archival_photo_form").serialize(), null, "script");
  return false;
}

function search_the_closest_decimal(decimal_options, goal) {
  var closest = null;
  var theArray = [];
  $.each(decimal_options[0]["options"], function() {
    theArray.push(Number($(this).val()));
  });
  $.each(theArray, function(){
    if (closest == null || Math.abs(this - goal) < Math.abs(closest - goal)) {
      closest = this;
    }
  });
  return closest.toString();
}

function fill_inch_units(value, measurement) {
  decimal = value - Math.floor(value);

  if(Math.floor(value) > 0) {
    $("#"+measurement+"_view").val(Math.floor(value));
    $("#"+measurement+"_decimal").val(search_the_closest_decimal($("#"+measurement+"_decimal"), decimal));
  }
  else {
    $("#"+measurement+"_view").val("");
    $("#"+measurement+"_decimal").val(search_the_closest_decimal($("#"+measurement+"_decimal"), decimal));
  }
}

$(document).ready(function() {
  $('#original_unit').val($('#change_unit').val());
  if ($('#work_width').length > 0) {
    fill_inch_units($('#work_width').val(), 'width');
    fill_inch_units($('#work_height').val(), 'height');
  }
  setup_datepicker();
  setup_timepicker();
  $("#work_circa").inputmask("9999[-9999]");
  $(".change_unit").on('change', function(e) {
    width_view = $('#width_view');
    height_view = $('#height_view');

    width_decimal = $('#width_decimal');
    height_decimal = $('#height_decimal');

    work_width = $('#work_width');
    work_height = $('#work_height');

    change_unit = $('#change_unit');
    unit = change_unit.val().toLowerCase();
    original = $('#original_unit');
    original_unit = original.val().toLowerCase();

    if (unit !== 'inches') {
      width_decimal.parent().hide();
      height_decimal.parent().hide();

      width_view.parent().addClass('col-lg-12').removeClass('col-lg-6');
      height_view.parent().addClass('col-lg-12').removeClass('col-lg-6');
    } else {
      width_decimal.parent().show();
      height_decimal.parent().show();

      width_view.parent().addClass('col-lg-6').removeClass('col-lg-12');
      height_view.parent().addClass('col-lg-6').removeClass('col-lg-12');
    }

    if(original_unit !== 'inches') {
      orig_width_val = Number(width_view.val());
      orig_height_val = Number(height_view.val());
    }
    else {
      orig_width_val = Number(width_view.val()) + Number(width_decimal.val());
      orig_height_val = Number(height_view.val()) + Number(height_decimal.val());
    }

    if (original_unit !== unit) {
      original.val(change_unit.val());
      if ((orig_width_val > 0) && $.isNumeric(orig_width_val)) {
        width = new Qty(orig_width_val + original_unit);
        new_width = width.to(unit).toPrec(0.1).scalar;
        inch_width = width.toPrec(0.01).to('inch').scalar;
        work_width.val(inch_width);
        if (unit !== 'inches') {
          width_view.val(new_width);
        }
        else {
          fill_inch_units(new_width, 'width');
        }
      }
      if ((orig_height_val > 0) && $.isNumeric(orig_height_val)) {
        height = new Qty(orig_height_val + original_unit);
        new_height = height.to(unit).toPrec(0.1).scalar;
        inch_height = height.toPrec(0.01).to('inch').scalar;
        work_height.val(inch_height);
        if (unit !== 'inches') {
          height_view.val(new_height);
        }
        else {
          fill_inch_units(new_height, 'height');
        }
      }
    } else {
      if ((orig_width_val > 0) && $.isNumeric(orig_width_val)) {
        if (unit !== 'inches') {
          width = new Qty(orig_width_val + original_unit);
          inch_width = width.toPrec(0.01).to('inch').scalar;
          work_width.val(inch_width);
        } else {
          work_width.val(orig_width_val);
        }
      }
      if ((orig_height_val > 0) && $.isNumeric(orig_height_val)) {
        if (unit !== 'inches') {
          height = new Qty(orig_height_val + original_unit);
          inch_height = height.toPrec(0.01).to('inch').scalar;
          work_height.val(inch_height);
        } else {
          work_height.val(orig_height_val);
        }
      }

    }
  }) // end change unit

  $('#mycarousel').jcarousel({
    visible: 2,
    scroll: 1
  });

  $('#works_images').jcarousel({
    visible: 3,
    scroll: 1
  });

  $(".content").hide();

  $('#new_provenance, #new_contact').bind("keyup keypress", function(e) {
    var code = e.keyCode || e.which;
    if (code  == 13 && e.target.tagName != 'TEXTAREA' ) {
      e.preventDefault();
      return false;
    }
  });

  if ($('.alert').text().length > 0) {
    $('.alert').fadeIn('fast').delay(5000).fadeOut('slow');
  }

  $("#search_work").keyup(function(event) {
    search_work();
  });

  $("#work_filter").change(function(event) {
    search_work();
  });

  $("#search_archival_photo").keyup(function(event) {
    search_archival_photo();
  });

  $("#archival_photo_filter").change(function(event) {
    search_archival_photo();
  });


  $('.new_photo, .new_attachment, .edit_photo').submit(function() {
    show_loader();
    return true;
  });

  $('input[type=file]').bootstrapFileInput();


  if(window.location.pathname == "/admin/works" || window.location.pathname == "/admin/exhibitions" ||
    window.location.pathname == "/admin/bibliographies" || window.location.pathname == "/admin/contacts") {
    query_string = window.location.search.substring(1);

    if(query_string != "") {
      var query = {};

      queries = query_string.split("&");

      for(i=0; i<queries.length; i++) {
        temp = decodeURIComponent(queries[i]).split('=');
        if(temp[0] != "search[save_search]") {
          query[temp[0]] = temp[1];
        }
      }

      var params = $.param(query);
      new_url = window.location.href.split("?")[0] + "?" + params;
      history.replaceState(null, "", new_url);
    }
  }

  $(document).on('click', '#restore_backup', function() {
    show_loader();
  });

  var md = new MobileDetect(window.navigator.userAgent);
  if(md.mobile()) {
    $("button.save-set").removeClass('save-set');
    $(".advanced-search").attr('href', '#');
  }
}); // end document ready

